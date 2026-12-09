import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// One raw HTTP exchange with Cloudinary, abstracted so the upload
/// logic (multipart body, retries, response parsing) is testable
/// without the network.
typedef CloudinaryTransport = Future<CloudinaryHttpResponse> Function(
  Uri uri,
  List<int> body,
  String contentType,
);

class CloudinaryHttpResponse {
  const CloudinaryHttpResponse(this.statusCode, this.body);

  final int statusCode;
  final String body;
}

/// Upload failure with a user-honest reason. [retryable] marks
/// transient failures (network, timeout, 5xx) worth one more try;
/// 4xx rejections (bad preset, disallowed format, too large) are not.
class CloudinaryUploadException implements Exception {
  const CloudinaryUploadException(this.message, {this.retryable = false});

  final String message;
  final bool retryable;

  @override
  String toString() => message;
}

/// Unsigned Cloudinary uploads for ad/profile images.
///
/// Firebase Storage requires a paid plan on the new project, so
/// images go to Cloudinary's free tier instead: an unsigned upload
/// preset only — no API secret exists in the app. There is no HTTP
/// client package in pubspec, so the multipart request is built by
/// hand over `dart:io` [HttpClient].
class CloudinaryImageService {
  CloudinaryImageService({
    CloudinaryTransport? transport,
    this.maxAttempts = 2,
    this.retryDelay = const Duration(seconds: 1),
  }) : _transport = transport ?? _httpTransport;

  static const String cloudName = 'mjqkcbbc';
  static const String uploadPreset = 'baddilha_ads';

  /// At most this many photos per ad (first one is the cover).
  static const int maxImagesPerAd = 6;

  /// Cloudinary free-plan image limit; checked before uploading so
  /// the user gets an honest error instead of a server rejection.
  static const int maxImageBytes = 10 * 1024 * 1024;

  static const Set<String> allowedExtensions = {'jpg', 'jpeg', 'png', 'webp'};

  static Uri get uploadUri =>
      Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');

  final CloudinaryTransport _transport;
  final int maxAttempts;
  final Duration retryDelay;

  /// Uploads one picked image and returns its secure URL.
  Future<String> upload(XFile file) async {
    final bytes = await file.readAsBytes();
    return uploadBytes(bytes, fileName: file.name);
  }

  /// Uploads raw image bytes under [fileName] (extension decides the
  /// content type and must be jpg/png/webp, matching the preset).
  Future<String> uploadBytes(
    List<int> bytes, {
    required String fileName,
  }) async {
    validate(bytes, fileName: fileName);
    final boundary = 'baddilha-${DateTime.now().microsecondsSinceEpoch}-'
        '${Random().nextInt(1 << 32)}';
    final body = buildMultipartBody(
      bytes,
      fileName: fileName,
      boundary: boundary,
    );
    final contentType = 'multipart/form-data; boundary=$boundary';

    CloudinaryUploadException? lastError;
    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final response = await _transport(uploadUri, body, contentType);
        return parseUploadResponse(response.statusCode, response.body);
      } on CloudinaryUploadException catch (error) {
        lastError = error;
        if (!error.retryable || attempt == maxAttempts) rethrow;
      } catch (error) {
        lastError = CloudinaryUploadException(
          'Image upload failed: $error',
          retryable: true,
        );
        if (attempt == maxAttempts) throw lastError;
      }
      if (retryDelay > Duration.zero) await Future<void>.delayed(retryDelay);
    }
    throw lastError ?? const CloudinaryUploadException('Image upload failed');
  }

  /// Uploads [files] one by one, reporting `done/total` after each.
  /// All-or-nothing: the first failure aborts and throws, so callers
  /// never publish an ad with silently missing photos. (Photos that
  /// already uploaded stay in Cloudinary unreferenced; unsigned
  /// uploads cannot delete them from the client.)
  Future<List<String>> uploadAll(
    List<XFile> files, {
    void Function(int done, int total)? onProgress,
  }) async {
    final urls = <String>[];
    for (final file in files) {
      urls.add(await upload(file));
      onProgress?.call(urls.length, files.length);
    }
    return urls;
  }

  static void validate(List<int> bytes, {required String fileName}) {
    if (bytes.isEmpty) {
      throw const CloudinaryUploadException('Image file is empty');
    }
    if (bytes.length > maxImageBytes) {
      throw const CloudinaryUploadException(
        'Image is larger than 10 MB',
      );
    }
    if (!allowedExtensions.contains(extensionOf(fileName))) {
      throw const CloudinaryUploadException(
        'Only JPG, PNG or WebP images are allowed',
      );
    }
  }

  static String extensionOf(String fileName) {
    final dot = fileName.lastIndexOf('.');
    if (dot < 0 || dot == fileName.length - 1) return '';
    return fileName.substring(dot + 1).toLowerCase();
  }

  static String contentTypeFor(String fileName) =>
      switch (extensionOf(fileName)) {
        'png' => 'image/png',
        'webp' => 'image/webp',
        _ => 'image/jpeg',
      };

  /// Multipart body with the unsigned preset field and the file part.
  /// The preset itself pins the folder and allowed formats.
  static List<int> buildMultipartBody(
    List<int> bytes, {
    required String fileName,
    required String boundary,
  }) {
    final safeName = fileName.replaceAll(RegExp(r'["\r\n]'), '_');
    final head = StringBuffer()
      ..write('--$boundary\r\n')
      ..write('Content-Disposition: form-data; name="upload_preset"\r\n\r\n')
      ..write('$uploadPreset\r\n')
      ..write('--$boundary\r\n')
      ..write(
        'Content-Disposition: form-data; name="file"; '
        'filename="$safeName"\r\n',
      )
      ..write('Content-Type: ${contentTypeFor(fileName)}\r\n\r\n');
    final tail = '\r\n--$boundary--\r\n';
    return (BytesBuilder()
          ..add(utf8.encode(head.toString()))
          ..add(bytes)
          ..add(utf8.encode(tail)))
        .toBytes();
  }

  /// Extracts `secure_url` from a Cloudinary response, or throws with
  /// the server's own error message when it sent one.
  static String parseUploadResponse(int statusCode, String body) {
    Map<String, dynamic>? json;
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) json = decoded;
    } catch (_) {
      json = null;
    }
    if (statusCode >= 200 && statusCode < 300) {
      final url = (json?['secure_url'] ?? json?['url'])?.toString() ?? '';
      if (url.isNotEmpty) return url;
      throw const CloudinaryUploadException(
        'Upload finished without an image URL',
        retryable: true,
      );
    }
    final serverMessage =
        (json?['error'] as Map<String, dynamic>?)?['message']?.toString();
    throw CloudinaryUploadException(
      serverMessage == null || serverMessage.isEmpty
          ? 'Image upload was rejected (HTTP $statusCode)'
          : 'Image upload was rejected: $serverMessage',
      retryable: statusCode >= 500,
    );
  }

  static Future<CloudinaryHttpResponse> _httpTransport(
    Uri uri,
    List<int> body,
    String contentType,
  ) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 30);
    try {
      final request = await client.postUrl(uri);
      request.headers.contentType = ContentType.parse(contentType);
      request.contentLength = body.length;
      request.add(body);
      final response = await request.close().timeout(
            const Duration(seconds: 60),
          );
      final text = await response.transform(utf8.decoder).join();
      return CloudinaryHttpResponse(response.statusCode, text);
    } on TimeoutException {
      throw const CloudinaryUploadException(
        'Image upload timed out',
        retryable: true,
      );
    } finally {
      client.close(force: true);
    }
  }
}
