import 'dart:io';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:swap_me/core/network/cloudinary_image_service.dart';
import 'package:swap_me/features/ads/data/model/ad_image_item.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';

AdsModel _ad({String image = '', List<String>? images}) => AdsModel(
      name: 'Bike',
      image: image,
      images: images,
      desc: 'desc',
      categoryName: 'Sports',
      productName: 'Bicycles',
      dateTime: '2026-12-09',
    );

void main() {
  group('AdsModel images', () {
    test('legacy single image reads as a one-photo list', () {
      final ad = AdsModel.fromFireStore({'image': 'https://x/1.jpg'});
      expect(ad.allImages, ['https://x/1.jpg']);
      expect(ad.toFireStore()['image'], 'https://x/1.jpg');
      expect(ad.toFireStore()['images'], ['https://x/1.jpg']);
    });

    test('stored list wins, cover is first, blanks/dupes dropped', () {
      final ad = AdsModel.fromFireStore({
        'image': 'https://x/old.jpg',
        'images': ['https://x/1.jpg', '', 'https://x/2.jpg', 'https://x/1.jpg'],
      });
      expect(ad.allImages, ['https://x/1.jpg', 'https://x/2.jpg']);
      expect(ad.toFireStore()['image'], 'https://x/1.jpg');
    });

    test('photo-less ad stays empty', () {
      expect(_ad().allImages, isEmpty);
      expect(_ad().toFireStore()['images'], isEmpty);
    });

    test('constructor normalizes the given list', () {
      final ad = _ad(image: 'a', images: ['b', 'c']);
      expect(ad.allImages, ['b', 'c']);
    });
  });

  group('AdImageItem ordering', () {
    final items = [
      const AdImageItem.existing('a'),
      const AdImageItem.existing('b'),
      const AdImageItem.existing('c'),
    ];

    test('moved reorders without mutating the original', () {
      final moved = AdImageItem.moved(items, 0, 2);
      expect(moved.map((i) => i.key), ['b', 'c', 'a']);
      expect(items.map((i) => i.key), ['a', 'b', 'c']);
    });

    test('moved clamps out-of-range indexes', () {
      expect(
          AdImageItem.moved(items, 9, -3).map((i) => i.key), ['c', 'a', 'b']);
    });

    test('capped keeps the earliest photos up to the cap', () {
      final many = [
        for (var i = 0; i < 8; i++) AdImageItem.existing('$i'),
      ];
      expect(AdImageItem.capped(many, 6).length, 6);
      expect(AdImageItem.capped(many, 6).last.key, '5');
    });
  });

  group('CloudinaryImageService', () {
    test('multipart body carries preset, file name, type and bytes', () {
      final body = CloudinaryImageService.buildMultipartBody(
        [1, 2, 3],
        fileName: 'photo.png',
        boundary: 'BOUNDARY',
      );
      final text = latin1.decode(body);
      expect(text, contains('name="upload_preset"'));
      expect(text, contains(CloudinaryImageService.uploadPreset));
      expect(text, contains('filename="photo.png"'));
      expect(text, contains('Content-Type: image/png'));
      expect(text, endsWith('--BOUNDARY--\r\n'));
      expect(body, containsAllInOrder([1, 2, 3]));
    });

    test('content types follow the preset formats', () {
      expect(CloudinaryImageService.contentTypeFor('a.JPG'), 'image/jpeg');
      expect(CloudinaryImageService.contentTypeFor('a.webp'), 'image/webp');
      expect(CloudinaryImageService.extensionOf('noext'), '');
    });

    test('validation rejects empty, oversized and wrong-format files', () {
      expect(
        () => CloudinaryImageService.validate([], fileName: 'a.jpg'),
        throwsA(isA<CloudinaryUploadException>()),
      );
      expect(
        () => CloudinaryImageService.validate([1], fileName: 'a.gif'),
        throwsA(isA<CloudinaryUploadException>()),
      );
      expect(
        () => CloudinaryImageService.validate(
          List.filled(CloudinaryImageService.maxImageBytes + 1, 0),
          fileName: 'a.jpg',
        ),
        throwsA(isA<CloudinaryUploadException>()),
      );
    });

    test('parse returns secure_url and surfaces server errors', () {
      expect(
        CloudinaryImageService.parseUploadResponse(
          200,
          jsonEncode({'secure_url': 'https://res.cloudinary.com/x.jpg'}),
        ),
        'https://res.cloudinary.com/x.jpg',
      );
      expect(
        () => CloudinaryImageService.parseUploadResponse(
          400,
          jsonEncode({
            'error': {'message': 'Upload preset not found'}
          }),
        ),
        throwsA(
          isA<CloudinaryUploadException>()
              .having((e) => e.message, 'message',
                  contains('Upload preset not found'))
              .having((e) => e.retryable, 'retryable', isFalse),
        ),
      );
      expect(
        () => CloudinaryImageService.parseUploadResponse(503, 'oops'),
        throwsA(
          isA<CloudinaryUploadException>()
              .having((e) => e.retryable, 'retryable', isTrue),
        ),
      );
    });

    test('upload retries a transient failure once, then succeeds', () async {
      var calls = 0;
      final service = CloudinaryImageService(
        retryDelay: Duration.zero,
        transport: (uri, body, contentType) async {
          calls++;
          expect(uri.toString(), contains('/mjqkcbbc/image/upload'));
          if (calls == 1) {
            return const CloudinaryHttpResponse(503, 'busy');
          }
          return CloudinaryHttpResponse(
            200,
            jsonEncode({'secure_url': 'https://res.cloudinary.com/ok.jpg'}),
          );
        },
      );
      final url = await service.uploadBytes([9, 9], fileName: 'a.jpg');
      expect(url, 'https://res.cloudinary.com/ok.jpg');
      expect(calls, 2);
    });

    test('upload does not retry a 4xx rejection', () async {
      var calls = 0;
      final service = CloudinaryImageService(
        retryDelay: Duration.zero,
        transport: (uri, body, contentType) async {
          calls++;
          return const CloudinaryHttpResponse(400, '{"error":{}}');
        },
      );
      await expectLater(
        service.uploadBytes([9], fileName: 'a.jpg'),
        throwsA(isA<CloudinaryUploadException>()),
      );
      expect(calls, 1);
    });

    test('uploadAll reports progress and aborts on first failure', () async {
      var calls = 0;
      final service = CloudinaryImageService(
        retryDelay: Duration.zero,
        maxAttempts: 1,
        transport: (uri, body, contentType) async {
          calls++;
          if (calls == 2) {
            return const CloudinaryHttpResponse(400, '{"error":{}}');
          }
          return CloudinaryHttpResponse(
            200,
            jsonEncode({'secure_url': 'https://res.cloudinary.com/$calls.jpg'}),
          );
        },
      );
      final dir = await Directory.systemTemp.createTemp('baddilha-test');
      addTearDown(() => dir.delete(recursive: true));
      final files = <XFile>[];
      for (final name in ['a.jpg', 'b.jpg', 'c.jpg']) {
        final file = File('${dir.path}/$name');
        await file.writeAsBytes([1, 2, 3]);
        files.add(XFile(file.path));
      }
      final progress = <String>[];
      await expectLater(
        service.uploadAll(
          files,
          onProgress: (done, total) => progress.add('$done/$total'),
        ),
        throwsA(isA<CloudinaryUploadException>()),
      );
      // First photo uploaded and reported; third never attempted.
      expect(progress, ['1/3']);
      expect(calls, 2);
    });
  });
}
