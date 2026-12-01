import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snow_village/data/purchase_service.dart';

void main() {
  test('RevenueCat code 20 is the pending payment, decided by number', () {
    expect(
      PurchasesErrorCode.values[20],
      PurchasesErrorCode.paymentPendingError,
    );
    expect(
      outcomeOfError(PurchasesErrorHelper.getErrorCode(_err('20'))),
      PurchaseOutcome.pending,
    );
  });

  test('pending is neither a failure nor a cancel', () {
    expect(
      outcomeOfError(PurchasesErrorCode.paymentPendingError),
      PurchaseOutcome.pending,
    );
    expect(
      outcomeOfError(PurchasesErrorCode.purchaseCancelledError),
      PurchaseOutcome.cancelled,
    );
    expect(
      outcomeOfError(PurchasesErrorCode.storeProblemError),
      PurchaseOutcome.failed,
    );
  });

  test('every error code: only 20 blocks as pending, only 1 is silent, '
      'none of the rest is proof that nothing was paid', () {
    for (final code in PurchasesErrorCode.values) {
      final expected = switch (code.index) {
        20 => PurchaseOutcome.pending,
        1 => PurchaseOutcome.cancelled,
        _ => PurchaseOutcome.failed,
      };
      expect(outcomeOfError(code), expected, reason: '$code');
    }
    expect(PurchasesErrorCode.paymentPendingError.index, 20);
    expect(PurchasesErrorCode.purchaseCancelledError.index, 1);
  });

  group('checking after a purchase that ended without success', () {
    const me = '00000000-0000-4000-8000-000000000001';

    test(
      'watched for ten minutes, never blocks, pass arriving is noticed',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final s = PurchaseService(prefs);
        s.markChecking(me, 1, DateTime.now());
        expect(s.isChecking(me, 1), isTrue);
        expect(s.isPending(me, 1), isFalse, reason: 'the button stays open');
        expect(s.awaitedTiers(me), [1]);
        expect(await s.settlePending(me, () async => {1: 0}), isEmpty);
        expect(await s.settlePending(me, () async => {1: 1}), [1]);
        expect(s.isChecking(me, 1), isFalse);
      },
    );

    test('the mark is gone after ten minutes', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final started = DateTime(2026, 12, 1, 22);
      var now = started;
      final c = PendingPurchases(
        prefs,
        now: () => now,
        prefsKey: PendingPurchases.checkingKey,
        ttl: PendingPurchases.checkingTtl,
      );
      c.mark(me, 'snowvillage_big_village', started);
      now = started.add(const Duration(minutes: 9, seconds: 59));
      expect(c.isPending(me, 'snowvillage_big_village'), isTrue);
      now = started.add(const Duration(minutes: 10));
      expect(c.isPending(me, 'snowvillage_big_village'), isFalse);
    });

    test(
      'no mark at all: a foreground read still notices a pass that was not '
      'there at the last reading, and an unused pass is not announced twice',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final s = PurchaseService(prefs);
        var reads = 0;
        Future<Map<int, int>> wallet(int n) async {
          reads++;
          return {1: n};
        }

        expect(await s.settlePending(me, () => wallet(0)), isEmpty);
        expect(reads, 0, reason: 'not read unless asked to');
        expect(
          await s.settlePending(me, () => wallet(0), always: true),
          isEmpty,
        );
        expect(reads, 1);
        expect(await s.settlePending(me, () => wallet(1), always: true), [1]);
        expect(
          await s.settlePending(me, () => wallet(1), always: true),
          isEmpty,
        );
      },
    );

    test('the first reading on a device announces nothing', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final s = PurchaseService(prefs);
      expect(
        await s.settlePending(me, () async => {2: 1}, always: true),
        isEmpty,
      );
    });
  });

  group('pending purchases on the device', () {
    const me = '00000000-0000-4000-8000-000000000001';
    const other = '00000000-0000-4000-8000-000000000002';
    late SharedPreferences prefs;
    var now = DateTime(2026, 11, 30, 12);
    PendingPurchases store() => PendingPurchases(prefs, now: () => now);

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      now = DateTime(2026, 11, 30, 12);
    });

    test('survives a restart (new instance)', () {
      store().mark(me, 'snowvillage_expand_2', now);
      expect(store().isPending(me, 'snowvillage_expand_2'), isTrue);
      expect(
        PurchaseService(prefs).isPending(me, 2),
        isTrue,
        reason: 'tier 2 = snowvillage_expand_2',
      );
    });

    test('only that product is blocked', () {
      PurchaseService(prefs).markPending(me, 2, now);
      final s = PurchaseService(prefs);
      expect(s.isPending(me, 2), isTrue);
      expect(s.isPending(me, 1), isFalse);
      expect(s.isPending(me, 3), isFalse);
    });

    test('another install id does not see it', () {
      store().mark(me, 'snowvillage_expand_2', now);
      expect(store().isPending(other, 'snowvillage_expand_2'), isFalse);
    });

    test('clears when the credit arrives', () {
      final s = PurchaseService(prefs)..markPending(me, 2, now);
      s.clearPending(me, 2);
      expect(PurchaseService(prefs).isPending(me, 2), isFalse);
    });

    test('expires exactly 72 hours after the payment started', () {
      // Payment sheet opened 10 minutes before the pending answer was recorded.
      final started = now;
      now = now.add(const Duration(minutes: 10));
      store().mark(me, 'snowvillage_expand_2', started);
      now = started.add(const Duration(hours: 72) - const Duration(seconds: 1));
      expect(store().isPending(me, 'snowvillage_expand_2'), isTrue);
      now = now.add(const Duration(seconds: 1));
      expect(store().isPending(me, 'snowvillage_expand_2'), isFalse);
      expect(prefs.getString(PendingPurchases.pendingKey), isNull);
    });
  });

  group('awaited pass reaching the wallet outside the upgrade sheet', () {
    const me = '00000000-0000-4000-8000-000000000001';
    late SharedPreferences prefs;
    final now = DateTime.now();

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    test('nothing awaited: the wallet is not read', () async {
      var reads = 0;
      final arrived = await PurchaseService(prefs).settlePending(me, () async {
        reads++;
        return {2: 1};
      });
      expect(arrived, isEmpty);
      expect(reads, 0);
    });

    test('pass not there yet: stays pending', () async {
      final s = PurchaseService(prefs)..markPending(me, 2, now);
      var reads = 0;
      final arrived = await s.settlePending(
        me,
        () async {
          reads++;
          return {1: 0, 2: 0, 3: 0, 4: 0};
        },
        attempts: 3,
        gap: Duration.zero,
      );
      expect(arrived, isEmpty);
      expect(reads, 3);
      expect(s.isPending(me, 2), isTrue);
    });

    test(
      'pass arrives on a later read: reported once, cleared, screens told',
      () async {
        final s = PurchaseService(prefs)
          ..markPending(me, 2, now)
          ..markPending(me, 3, now);
        var changes = 0;
        final sub = s.changes.listen((_) => changes++);
        var reads = 0;
        Future<Map<int, int>> wallet() async => {2: ++reads >= 2 ? 1 : 0, 3: 0};
        expect(
          await s.settlePending(me, wallet, attempts: 5, gap: Duration.zero),
          [2],
        );
        await Future<void>.delayed(Duration.zero);
        expect(reads, 2);
        expect(changes, 1);
        expect(s.pendingTiers(me), [3], reason: 'tier 3 is still awaited');
        expect(await s.settlePending(me, wallet), isEmpty);
        await sub.cancel();
      },
    );

    test('a failed wallet read keeps the mark and does not throw', () async {
      final s = PurchaseService(prefs)..markPending(me, 2, now);
      final arrived = await s.settlePending(me, () async => throw Exception());
      expect(arrived, isEmpty);
      expect(s.isPending(me, 2), isTrue);
    });
  });
}

PlatformException _err(String code) => PlatformException(code: code);
