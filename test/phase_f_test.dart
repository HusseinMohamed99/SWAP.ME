import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:swap_me/core/helpers/constants/app_constants.dart';
import 'package:swap_me/core/remote_config/app_version_gate.dart';
import 'package:swap_me/features/profile/data/account_deletion.dart';

DeletionRequestInfo _request(
  String id, {
  String sender = 'me',
  String receiver = 'other',
  String status = 'pending',
  String chainId = '',
  String sibling = '',
  List<String> participants = const [],
}) {
  return DeletionRequestInfo(
    id: id,
    senderId: sender,
    receiverId: receiver,
    status: status,
    chainId: chainId,
    chainSiblingRequestId: sibling,
    chainParticipantIds: participants,
  );
}

void main() {
  group('account deletion request plan', () {
    test('pending sent is cancelled, pending incoming is rejected', () {
      final plan = planRequestActions(
        uid: 'me',
        requests: [
          _request('sent'),
          _request('incoming', sender: 'other', receiver: 'me'),
        ],
      );
      expect(plan, hasLength(2));
      expect(plan[0].requestId, 'sent');
      expect(plan[0].action, RequestDeletionAction.cancelMine);
      expect(plan[0].newStatus, 'cancelled');
      expect(plan[1].requestId, 'incoming');
      expect(plan[1].action, RequestDeletionAction.rejectIncoming);
      expect(plan[1].newStatus, 'rejected');
    });

    test('accepted, completed and terminal requests are kept', () {
      final plan = planRequestActions(
        uid: 'me',
        requests: [
          _request('a', status: 'accepted'),
          _request('b', sender: 'other', receiver: 'me', status: 'completed'),
          _request('c', status: 'rejected'),
          _request('d', sender: 'other', receiver: 'me', status: 'cancelled'),
        ],
      );
      expect(plan, isEmpty);
    });

    test('broken chain leg I only participate in is cancelled last', () {
      // I am B: leg1 is A->B (incoming, I reject it), leg2 is
      // A->C where I am only a chain participant. Rejecting leg1
      // breaks the chain, so leg2 is cancelled after it.
      final plan = planRequestActions(
        uid: 'me',
        requests: [
          _request(
            'chain_2',
            sender: 'a',
            receiver: 'c',
            chainId: 'chain',
            sibling: 'chain_1',
            participants: ['a', 'me', 'c'],
          ),
          _request(
            'chain_1',
            sender: 'a',
            receiver: 'me',
            chainId: 'chain',
            sibling: 'chain_2',
            participants: ['a', 'me', 'c'],
          ),
        ],
      );
      expect(plan.map((action) => action.requestId), ['chain_1', 'chain_2']);
      expect(plan.first.action, RequestDeletionAction.rejectIncoming);
      expect(plan.last.action, RequestDeletionAction.cancelBrokenChainLeg);
      expect(plan.last.newStatus, 'cancelled');
    });

    test('chain leg is kept while its sibling is not broken', () {
      // My leg was already accepted; the other leg is still
      // pending between A and C. Nothing of mine can cancel it.
      final plan = planRequestActions(
        uid: 'me',
        requests: [
          _request(
            'chain_1',
            sender: 'a',
            receiver: 'me',
            status: 'accepted',
            chainId: 'chain',
            sibling: 'chain_2',
            participants: ['a', 'me', 'c'],
          ),
          _request(
            'chain_2',
            sender: 'a',
            receiver: 'c',
            chainId: 'chain',
            sibling: 'chain_1',
            participants: ['a', 'me', 'c'],
          ),
        ],
      );
      expect(plan, isEmpty);
    });

    test('chain leg is cancelled when sibling was already rejected', () {
      final plan = planRequestActions(
        uid: 'me',
        requests: [
          _request(
            'chain_1',
            sender: 'a',
            receiver: 'me',
            status: 'rejected',
            chainId: 'chain',
            sibling: 'chain_2',
            participants: ['a', 'me', 'c'],
          ),
          _request(
            'chain_2',
            sender: 'a',
            receiver: 'c',
            chainId: 'chain',
            sibling: 'chain_1',
            participants: ['a', 'me', 'c'],
          ),
        ],
      );
      expect(plan, hasLength(1));
      expect(plan.single.requestId, 'chain_2');
      expect(plan.single.action, RequestDeletionAction.cancelBrokenChainLeg);
    });

    test('initiator cancels both pending chain legs as sender', () {
      final plan = planRequestActions(
        uid: 'me',
        requests: [
          _request(
            'chain_1',
            receiver: 'b',
            chainId: 'chain',
            sibling: 'chain_2',
            participants: ['me', 'b', 'c'],
          ),
          _request(
            'chain_2',
            receiver: 'c',
            chainId: 'chain',
            sibling: 'chain_1',
            participants: ['me', 'b', 'c'],
          ),
        ],
      );
      expect(plan, hasLength(2));
      expect(
        plan.every(
          (action) => action.action == RequestDeletionAction.cancelMine,
        ),
        isTrue,
      );
    });

    test('requests not mentioning me are never touched', () {
      final plan = planRequestActions(
        uid: 'me',
        requests: [_request('x', sender: 'a', receiver: 'b')],
      );
      expect(plan, isEmpty);
    });
  });

  group('account deletion order and helpers', () {
    test('auth is the last stage, profile right before it', () {
      expect(AccountDeletionStage.values, [
        AccountDeletionStage.requests,
        AccountDeletionStage.ads,
        AccountDeletionStage.subcollections,
        AccountDeletionStage.profile,
        AccountDeletionStage.auth,
      ]);
    });

    test('reauth is needed for a stale or unknown sign-in only', () {
      final now = DateTime(2026, 12, 9, 18);
      expect(
        accountDeletionNeedsReauth(
          lastSignInTime: now.subtract(const Duration(minutes: 2)),
          now: now,
        ),
        isFalse,
      );
      expect(
        accountDeletionNeedsReauth(
          lastSignInTime: now.subtract(const Duration(minutes: 6)),
          now: now,
        ),
        isTrue,
      );
      expect(
        accountDeletionNeedsReauth(lastSignInTime: null, now: now),
        isTrue,
      );
    });

    test('deletion batches chunk at 400 and keep every item', () {
      final items = List.generate(950, (i) => i);
      final batches = deletionBatches(items);
      expect(batches.map((batch) => batch.length), [400, 400, 150]);
      expect(batches.expand((batch) => batch), items);
      expect(deletionBatches(<int>[]), isEmpty);
    });
  });

  group('version 2.2.0+4', () {
    test('constants and pubspec agree', () async {
      expect(AppConstants.appVersion, '2.2.0');
      expect(AppConstants.appBuildNumber, '4');
      final pubspec = await File('pubspec.yaml').readAsString();
      expect(pubspec, contains('version: 2.2.0+4'));
    });

    test('RC defaults never force an update on 2.2.0, 2.1.0 or 2.0.0', () {
      expect(RemoteConfigValues.defaults.latestVersion, '2.2.0');
      expect(RemoteConfigValues.defaults.minSupportedVersion, '2.0.0');
      expect(RemoteConfigValues.defaults.forceUpdate, isFalse);
      for (final current in ['2.2.0', '2.1.0', '2.0.0']) {
        final decision = evaluateGate(
          currentVersion: current,
          values: RemoteConfigValues.defaults,
        );
        expect(decision.requiresUpdate, isFalse, reason: current);
      }
      final map = RemoteConfigValues.defaultsMap;
      expect(map[RemoteConfigKeys.latestVersion], '2.2.0');
      expect(map[RemoteConfigKeys.minSupportedVersion], '2.0.0');
    });

    test('ar/en keys match and include the deletion strings', () async {
      final ar = jsonDecode(
        await File('lib/core/localization/app_ar.arb').readAsString(),
      ) as Map<String, dynamic>;
      final en = jsonDecode(
        await File('lib/core/localization/app_en.arb').readAsString(),
      ) as Map<String, dynamic>;
      final arKeys = ar.keys.where((key) => !key.startsWith('@')).toSet();
      final enKeys = en.keys.where((key) => !key.startsWith('@')).toSet();
      expect(arKeys, enKeys);
      for (final key in [
        'deleteAccount',
        'deleteAccountTitle',
        'deleteAccountBody',
        'deleteAccountLimits',
        'deleteAccountConfirm',
        'deleteAccountPasswordTitle',
        'deleteAccountPartial',
        'deleteAccountSuccess',
      ]) {
        expect(arKeys, contains(key), reason: key);
        expect((ar[key] as String).trim(), isNotEmpty, reason: key);
        expect((en[key] as String).trim(), isNotEmpty, reason: key);
      }
    });
  });
}
