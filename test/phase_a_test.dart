import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/features/chat/data/model/chat_models.dart';
import 'package:swap_me/features/notifications/data/model/notification_model.dart';
import 'package:swap_me/features/ratings/data/model/rating_models.dart';
import 'package:swap_me/features/swap_requests/data/model/swap_request_model.dart';

SwapRequestModel request({
  SwapRequestStatus status = SwapRequestStatus.accepted,
  String senderConfirmedAt = '',
  String receiverConfirmedAt = '',
}) {
  return SwapRequestModel(
    id: 'r1',
    senderId: 'sender-1',
    receiverId: 'receiver-1',
    senderAdId: 'ad-sender',
    receiverAdId: 'ad-receiver',
    senderAdName: 'iPhone 12',
    receiverAdName: 'لابتوب',
    status: status,
    senderConfirmedAt: senderConfirmedAt,
    receiverConfirmedAt: receiverConfirmedAt,
    createdAt: '2026-12-09T10:00:00.000',
    updatedAt: '2026-12-09T10:00:00.000',
  );
}

void main() {
  group('Chat access follows the swap request', () {
    test('only the two parties of an accepted/completed swap can chat', () {
      expect(request().canChatBy('sender-1'), isTrue);
      expect(request().canChatBy('receiver-1'), isTrue);
      expect(request().canChatBy('stranger'), isFalse);
      expect(request().canChatBy(null), isFalse);
      expect(
        request(status: SwapRequestStatus.completed).canChatBy('sender-1'),
        isTrue,
      );
      for (final status in [
        SwapRequestStatus.pending,
        SwapRequestStatus.rejected,
        SwapRequestStatus.cancelled,
      ]) {
        expect(request(status: status).canChatBy('sender-1'), isFalse);
      }
    });

    test('chat summary round-trips with unread counters', () {
      const chat = ChatModel(
        id: 'r1',
        swapRequestId: 'r1',
        senderId: 'sender-1',
        receiverId: 'receiver-1',
        participantIds: ['sender-1', 'receiver-1'],
        lastMessageText: 'نتقابل بكرة؟',
        lastMessageType: ChatMessageType.text,
        lastMessageSenderId: 'sender-1',
        lastMessageAt: '2026-12-09T11:00:00.000',
        unreadCounts: {'sender-1': 0, 'receiver-1': 3},
        createdAt: '2026-12-09T10:30:00.000',
      );
      final restored = ChatModel.fromFireStore('r1', chat.toFireStore());
      expect(restored.isParty('receiver-1'), isTrue);
      expect(restored.isParty('stranger'), isFalse);
      expect(restored.otherPartyId('sender-1'), 'receiver-1');
      expect(restored.unreadFor('receiver-1'), 3);
      expect(restored.unreadFor('sender-1'), 0);
      expect(restored.lastMessageType, ChatMessageType.text);
      expect(restored.sortKey, '2026-12-09T11:00:00.000');
    });
  });

  group('Chat message drafts', () {
    test('text must be non-empty and bounded', () {
      expect(
        ChatMessageModel.isValidDraft(
          type: ChatMessageType.text,
          text: '  أهلًا  ',
        ),
        isTrue,
      );
      expect(
        ChatMessageModel.isValidDraft(type: ChatMessageType.text, text: '   '),
        isFalse,
      );
      expect(
        ChatMessageModel.isValidDraft(
          type: ChatMessageType.text,
          text: 'a' * (ChatMessageModel.maxTextLength + 1),
        ),
        isFalse,
      );
    });

    test('image must be an https URL (Cloudinary)', () {
      expect(
        ChatMessageModel.isValidDraft(
          type: ChatMessageType.image,
          imageUrl: 'https://res.cloudinary.com/x/image.jpg',
        ),
        isTrue,
      );
      expect(
        ChatMessageModel.isValidDraft(
          type: ChatMessageType.image,
          imageUrl: 'http://example.com/x.jpg',
        ),
        isFalse,
      );
      expect(
        ChatMessageModel.isValidDraft(type: ChatMessageType.image),
        isFalse,
      );
    });

    test('location is hand-typed place text, coordinates optional', () {
      expect(
        ChatMessageModel.isValidDraft(
          type: ChatMessageType.location,
          locationText: 'قدام محطة مترو المعادي',
        ),
        isTrue,
      );
      expect(
        ChatMessageModel.isValidDraft(
          type: ChatMessageType.location,
          locationText: 'المعادي',
          latitude: 29.96,
          longitude: 31.25,
        ),
        isTrue,
      );
      // Half a coordinate pair, or out-of-range values, are refused.
      expect(
        ChatMessageModel.isValidDraft(
          type: ChatMessageType.location,
          locationText: 'المعادي',
          latitude: 29.96,
        ),
        isFalse,
      );
      expect(
        ChatMessageModel.isValidDraft(
          type: ChatMessageType.location,
          locationText: 'المعادي',
          latitude: 129.96,
          longitude: 31.25,
        ),
        isFalse,
      );
      expect(
        ChatMessageModel.isValidDraft(type: ChatMessageType.location),
        isFalse,
      );
    });

    test('coordinate pair parsing accepts hand-typed forms only', () {
      expect(
        ChatMessageModel.parseCoordinatePair('30.0444, 31.2357'),
        (30.0444, 31.2357),
      );
      expect(
        ChatMessageModel.parseCoordinatePair('30.0444 31.2357'),
        (30.0444, 31.2357),
      );
      expect(ChatMessageModel.parseCoordinatePair('القاهرة'), isNull);
      expect(ChatMessageModel.parseCoordinatePair('30.0444'), isNull);
      expect(ChatMessageModel.parseCoordinatePair('999, 31'), isNull);
      expect(ChatMessageModel.parseCoordinatePair(''), isNull);
    });

    test('message round-trips; coordinates omitted when absent', () {
      const message = ChatMessageModel(
        id: 'm1',
        senderId: 'sender-1',
        type: ChatMessageType.location,
        locationText: 'محطة المعادي',
        createdAt: '2026-12-09T11:00:00.000',
      );
      final map = message.toFireStore();
      expect(map.containsKey('latitude'), isFalse);
      final restored = ChatMessageModel.fromFireStore('m1', map);
      expect(restored.type, ChatMessageType.location);
      expect(restored.locationText, 'محطة المعادي');
      expect(restored.isMine('sender-1'), isTrue);
      expect(restored.isMine('receiver-1'), isFalse);
    });
  });

  group('Completion confirmation', () {
    test('first confirmation stamps only my side, status stays accepted', () {
      final update =
          request().confirmationUpdate('sender-1', '2026-12-09T12:00:00');
      expect(update, {
        'senderConfirmedAt': '2026-12-09T12:00:00',
        'updatedAt': '2026-12-09T12:00:00',
      });
    });

    test('second confirmation completes the swap', () {
      final update = request(senderConfirmedAt: '2026-12-09T12:00:00')
          .confirmationUpdate('receiver-1', '2026-12-09T13:00:00');
      expect(update['receiverConfirmedAt'], '2026-12-09T13:00:00');
      expect(update['status'], 'completed');
      expect(update['completedAt'], '2026-12-09T13:00:00');
    });

    test('nobody else can confirm, and never twice or before acceptance', () {
      expect(request().confirmationUpdate('stranger', 'now'), isEmpty);
      expect(request().canConfirmBy(null), isFalse);
      expect(
        request(senderConfirmedAt: 't').canConfirmBy('sender-1'),
        isFalse,
      );
      expect(
        request(status: SwapRequestStatus.pending).canConfirmBy('sender-1'),
        isFalse,
      );
      expect(
        request(status: SwapRequestStatus.completed).canConfirmBy('sender-1'),
        isFalse,
      );
    });

    test('completion is never a direct pending transition', () {
      final pending = request(status: SwapRequestStatus.pending);
      expect(
        pending.canTransitionTo(SwapRequestStatus.completed, 'receiver-1'),
        isFalse,
      );
      expect(
        pending.canTransitionTo(SwapRequestStatus.accepted, 'receiver-1'),
        isTrue,
      );
    });

    test('request round-trips confirmation fields; old docs default empty', () {
      final restored = SwapRequestModel.fromFireStore(
        'r1',
        request(
          status: SwapRequestStatus.completed,
          senderConfirmedAt: 'a',
          receiverConfirmedAt: 'b',
        ).toFireStore(),
      );
      expect(restored.isCompleted, isTrue);
      expect(restored.bothConfirmed, isTrue);
      final legacy = SwapRequestModel.fromFireStore('r1', {
        'senderId': 's',
        'receiverId': 'r',
        'status': 'accepted',
      });
      expect(legacy.senderConfirmedAt, '');
      expect(legacy.canConfirmBy('s'), isTrue);
    });
  });

  group('Ratings', () {
    test('rating opens only after completion, once per party', () {
      final completed = request(status: SwapRequestStatus.completed);
      expect(completed.canRateBy('sender-1', alreadyRated: false), isTrue);
      expect(completed.canRateBy('sender-1', alreadyRated: true), isFalse);
      expect(completed.canRateBy('stranger', alreadyRated: false), isFalse);
      expect(request().canRateBy('sender-1', alreadyRated: false), isFalse);
    });

    test('stars are 1-5 and the comment is bounded', () {
      expect(RatingModel.isValidDraft(stars: 1), isTrue);
      expect(RatingModel.isValidDraft(stars: 5, comment: 'تمام'), isTrue);
      expect(RatingModel.isValidDraft(stars: 0), isFalse);
      expect(RatingModel.isValidDraft(stars: 6), isFalse);
      expect(
        RatingModel.isValidDraft(
          stars: 5,
          comment: 'a' * (RatingModel.maxCommentLength + 1),
        ),
        isFalse,
      );
      expect(RatingModel.documentId('r1', 'sender-1'), 'r1_sender-1');
    });

    test('stats aggregate average, counts and history honestly', () {
      RatingModel rating(String id, String ratee, int stars, String at) {
        return RatingModel(
          id: id,
          swapRequestId: 'r-$id',
          raterId: 'someone',
          rateeId: ratee,
          stars: stars,
          createdAt: at,
        );
      }

      CompletedSwapModel swap(String id, List<String> parties, String at) {
        return CompletedSwapModel(
          id: id,
          swapRequestId: id,
          senderId: parties.first,
          receiverId: parties.last,
          participantIds: parties,
          completedAt: at,
        );
      }

      final stats = UserRatingStats.fromRecords(
        uid: 'me',
        ratings: [
          rating('1', 'me', 5, '2026-12-01'),
          rating('2', 'me', 4, '2026-12-02'),
          rating('3', 'other', 1, '2026-12-03'),
        ],
        completedSwaps: [
          swap('a', ['me', 'x'], '2026-12-01'),
          swap('b', ['y', 'me'], '2026-12-05'),
          swap('c', ['y', 'z'], '2026-12-06'),
        ],
      );
      expect(stats.ratingsCount, 2);
      expect(stats.averageStars, 4.5);
      expect(stats.averageLabel, '4.5');
      expect(stats.completedSwapsCount, 2);
      expect(stats.completedSwaps.first.id, 'b');

      final empty = UserRatingStats.fromRecords(
        uid: 'new-user',
        ratings: const [],
        completedSwaps: const [],
      );
      expect(empty.hasRatings, isFalse);
      expect(empty.averageLabel, '');
      expect(empty.completedSwapsCount, 0);
    });
  });

  group('Notifications carry the swap/chat reference', () {
    test('round-trips new fields; old documents default empty', () {
      const notification = NotificationModel(
        id: 'n1',
        title: 'رسالة جديدة',
        body: 'أهلًا',
        type: 'chat_message',
        senderId: 'sender-1',
        swapRequestId: 'r1',
        chatId: 'r1',
      );
      final restored = NotificationModel.fromFireStore(
        'n1',
        notification.toFireStore(),
      );
      expect(restored.swapRequestId, 'r1');
      expect(restored.chatId, 'r1');
      final legacy = NotificationModel.fromFireStore('n2', {
        'title': 'قديم',
        'body': '',
      });
      expect(legacy.swapRequestId, '');
      expect(legacy.chatId, '');
    });
  });

  group('Phase A surface', () {
    test('ar/en keys match and include the phase A strings', () async {
      final ar = jsonDecode(
        await File('lib/core/localization/app_ar.arb').readAsString(),
      ) as Map<String, dynamic>;
      final en = jsonDecode(
        await File('lib/core/localization/app_en.arb').readAsString(),
      ) as Map<String, dynamic>;
      expect(ar.keys.toSet(), en.keys.toSet());
      for (final key in [
        'chats',
        'openChat',
        'confirmSwapDone',
        'statusCompleted',
        'rateSwap',
        'noRatingsYet',
        'successfulSwapsHistory',
      ]) {
        expect(ar.containsKey(key), isTrue, reason: key);
        expect(en.containsKey(key), isTrue, reason: key);
      }
    });

    test('new custom icons are registered and exist', () async {
      for (final path in [
        AppAssets.iconChat,
        AppAssets.iconSend,
        AppAssets.iconStarFilled,
      ]) {
        expect(AppAssets.allIcons, contains(path));
        expect(await File(path).exists(), isTrue, reason: path);
      }
    });

    test('firestore rules guard chat, completion and ratings', () async {
      final rules = await File('firestore.rules').readAsString();
      // Chat: parties only, messages immutable.
      expect(rules, contains('match /chats/{chatId}'));
      expect(rules, contains('match /messages/{messageId}'));
      expect(rules, contains('allow update, delete: if false;'));
      // Completion: own stamp only, second confirmation completes.
      expect(rules, contains('confirmsCompletion()'));
      expect(rules, contains("'completed'"));
      // Ratings/completed records: create-once, verified parties.
      expect(rules, contains('match /completedSwaps/{requestId}'));
      expect(rules, contains('match /ratings/{ratingId}'));
      expect(rules, contains("request.resource.data.stars >= 1"));
      expect(rules, contains("request.resource.data.stars <= 5"));
    });
  });
}
