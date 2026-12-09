import 'package:flutter_test/flutter_test.dart';
import 'package:swap_me/features/ads/data/model/ads_model.dart';
import 'package:swap_me/features/swap_requests/data/model/swap_request_model.dart';

SwapRequestModel request({
  SwapRequestStatus status = SwapRequestStatus.pending,
}) {
  return SwapRequestModel(
    id: 'r1',
    senderId: 'sender-1',
    receiverId: 'receiver-1',
    senderAdId: 'ad-sender',
    receiverAdId: 'ad-receiver',
    senderAdName: 'iPhone 12',
    receiverAdName: 'لابتوب',
    message: 'يناسبك؟',
    status: status,
    createdAt: '2026-12-09T10:00:00.000',
    updatedAt: '2026-12-09T10:00:00.000',
  );
}

AdsModel ad({String? status}) {
  return AdsModel(
    adId: 'a1',
    iD: 'owner-1',
    name: 'iPhone 12',
    image: '',
    desc: 'حالة ممتازة',
    categoryName: 'إلكترونيات',
    productName: 'هواتف',
    dateTime: '2026-12-09T00:00:00.000',
    status: status ?? 'available',
  );
}

void main() {
  group('SwapRequestModel', () {
    test('round-trips through Firestore map', () {
      final restored = SwapRequestModel.fromFireStore(
        'r1',
        request().toFireStore(),
      );
      expect(restored.senderId, 'sender-1');
      expect(restored.receiverId, 'receiver-1');
      expect(restored.senderAdId, 'ad-sender');
      expect(restored.receiverAdId, 'ad-receiver');
      expect(restored.message, 'يناسبك؟');
      expect(restored.status, SwapRequestStatus.pending);
    });

    test('unknown stored status falls back to pending', () {
      final restored = SwapRequestModel.fromFireStore('r1', {
        'status': 'something-else',
      });
      expect(restored.status, SwapRequestStatus.pending);
    });

    test('incoming/outgoing are relative to the signed-in user', () {
      expect(request().isIncomingFor('receiver-1'), isTrue);
      expect(request().isOutgoingFor('receiver-1'), isFalse);
      expect(request().isOutgoingFor('sender-1'), isTrue);
      expect(request().isIncomingFor('sender-1'), isFalse);
      expect(request().isIncomingFor(null), isFalse);
    });

    test('only the receiver may accept or reject a pending request', () {
      final pending = request();
      expect(
        pending.canTransitionTo(SwapRequestStatus.accepted, 'receiver-1'),
        isTrue,
      );
      expect(
        pending.canTransitionTo(SwapRequestStatus.rejected, 'receiver-1'),
        isTrue,
      );
      expect(
        pending.canTransitionTo(SwapRequestStatus.accepted, 'sender-1'),
        isFalse,
      );
      expect(
        pending.canTransitionTo(SwapRequestStatus.rejected, 'stranger'),
        isFalse,
      );
    });

    test('only the sender may cancel a pending request', () {
      final pending = request();
      expect(
        pending.canTransitionTo(SwapRequestStatus.cancelled, 'sender-1'),
        isTrue,
      );
      expect(
        pending.canTransitionTo(SwapRequestStatus.cancelled, 'receiver-1'),
        isFalse,
      );
    });

    test('decided requests cannot move again', () {
      for (final status in [
        SwapRequestStatus.accepted,
        SwapRequestStatus.rejected,
        SwapRequestStatus.cancelled,
      ]) {
        final decided = request(status: status);
        expect(decided.isPending, isFalse);
        expect(
          decided.canTransitionTo(SwapRequestStatus.accepted, 'receiver-1'),
          isFalse,
        );
        expect(
          decided.canTransitionTo(SwapRequestStatus.cancelled, 'sender-1'),
          isFalse,
        );
        expect(decided.canRespondBy('receiver-1'), isFalse);
        expect(decided.canCancelBy('sender-1'), isFalse);
      }
    });

    test('pending is never a transition target', () {
      expect(
        request().canTransitionTo(SwapRequestStatus.pending, 'receiver-1'),
        isFalse,
      );
    });
  });

  group('AdsModel status', () {
    test('new ads are available by default', () {
      expect(ad().isAvailable, isTrue);
      expect(ad().isSwapped, isFalse);
      expect(ad().toFireStore()['status'], 'available');
    });

    test('swapped ads read back as swapped', () {
      final restored =
          AdsModel.fromFireStore(ad(status: 'swapped').toFireStore());
      expect(restored.isSwapped, isTrue);
      expect(restored.isAvailable, isFalse);
    });

    test('ads stored before phase 4 (no status) are available', () {
      final restored = AdsModel.fromFireStore({
        'name': 'كنبة',
        'iD': 'owner-1',
        'image': '',
        'desc': '',
        'categoryName': 'أثاث ومنزل',
        'productName': 'أثاث',
        'dateTime': '2026-12-09T00:00:00.000',
      });
      expect(restored.isAvailable, isTrue);
    });
  });
}
