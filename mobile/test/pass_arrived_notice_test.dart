// App root: a payment that was awaiting approval has put its pass in the wallet while the upgrade
// sheet is closed → the app says so on whatever screen is showing.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snow_village/data/purchase_service.dart';
import 'package:snow_village/data/remote_api.dart';
import 'package:snow_village/main.dart';
import 'package:snow_village/state/providers.dart';

const _installId = '00000000-0000-4000-8000-000000000000';
const _notice =
    'Your payment was approved and your pass is here. Use it in Grow the village.';

/// Billing itself is the store's; only the wallet check after it is under test.
class _NoStore extends PurchaseService {
  _NoStore(super.prefs);
  @override
  Future<void> start(String installId) async {}
  @override
  Future<void> refresh(String installId) async {}
}

void main() {
  /// Seconds after app start at which the webhook credits the tier 2 pass (null = never).
  int? creditAfter;
  late DateTime started;
  var walletReads = 0;

  Future<_NoStore> pumpApp(WidgetTester tester, {required bool awaited}) async {
    SharedPreferences.setMockInitialValues({
      'snowvill.identity.v1': jsonEncode({
        'installId': _installId,
        'owners': <String, String>{},
        'houses': <String, Object>{},
        'villages': <Object>[],
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    final purchases = _NoStore(prefs);
    if (awaited) purchases.markPending(_installId, 2, DateTime.now());
    started = tester.binding.clock.now();
    walletReads = 0;
    final api = RemoteApi(
      const RemoteConfig(url: 'https://p.supabase.co', anonKey: 'anon'),
      client: MockClient((req) async {
        Object? body;
        if (req.url.pathSegments.last == 'snowvill_wallet') {
          walletReads++;
          final t = tester.binding.clock.now().difference(started).inSeconds;
          final there = creditAfter != null && t >= creditAfter!;
          body = {
            'tiers': {'2': there ? 1 : 0},
          };
        }
        return http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
      }),
    );
    addTearDown(() => debugPrint('wallet reads: $walletReads'));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          remoteApiProvider.overrideWithValue(api),
          purchaseServiceProvider.overrideWithValue(purchases),
        ],
        child: const SnowVillageApp(locale: Locale('en')),
      ),
    );
    return purchases;
  }

  /// Advances [seconds] of app time, one second a step.
  Future<void> wait(WidgetTester tester, int seconds) async {
    for (var k = 0; k < seconds; k++) {
      await tester.pump(const Duration(seconds: 1));
    }
  }

  testWidgets('pass already in the wallet at app start → notice', (
    tester,
  ) async {
    creditAfter = 0;
    final purchases = await pumpApp(tester, awaited: true);
    await wait(tester, 2);
    expect(find.text(_notice), findsOneWidget);
    expect(purchases.isPending(_installId, 2), isFalse);
    await wait(tester, 10);
  });

  testWidgets('webhook credits 22 s after app start (measured on a phone) → '
      'notice still comes', (tester) async {
    creditAfter = 22;
    final purchases = await pumpApp(tester, awaited: true);
    await wait(tester, 20);
    expect(find.text(_notice), findsNothing);
    // The next wallet read (every 3 s) is at 24 s; the notice stays for 4 s.
    await wait(tester, 5);
    expect(find.text(_notice), findsOneWidget);
    expect(purchases.isPending(_installId, 2), isFalse);
    await wait(tester, 10);
  });

  testWidgets('nothing awaited → no notice', (tester) async {
    creditAfter = 0;
    await pumpApp(tester, awaited: false);
    await wait(tester, 5);
    expect(find.text(_notice), findsNothing);
  });

  testWidgets('approved minutes later while the app stays open → notice '
      'without a restart', (tester) async {
    creditAfter = 300;
    final purchases = await pumpApp(tester, awaited: true);
    await wait(tester, 299);
    expect(find.text(_notice), findsNothing);
    // Past the first minute the wallet is re-read every 30 s: at 300 s here.
    await wait(tester, 3);
    expect(find.text(_notice), findsOneWidget);
    expect(purchases.isPending(_installId, 2), isFalse);
    await wait(tester, 10);
  });

  testWidgets('in the background the wallet is not polled; returning to the '
      'foreground reads it → notice', (tester) async {
    creditAfter = 300;
    final purchases = await pumpApp(tester, awaited: true);
    await wait(tester, 100);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await wait(tester, 300);
    expect(find.text(_notice), findsNothing);
    expect(purchases.isPending(_installId, 2), isTrue);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await wait(tester, 3);
    expect(find.text(_notice), findsOneWidget);
    expect(purchases.isPending(_installId, 2), isFalse);
    await wait(tester, 10);
  });

  testWidgets('no pending record: returning to the foreground still reads the '
      'wallet, and a pass approved meanwhile is announced', (tester) async {
    creditAfter = 200;
    await pumpApp(tester, awaited: false);
    await wait(tester, 60);
    expect(walletReads, 0);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await wait(tester, 2);
    expect(walletReads, 1, reason: 'read on every return');
    expect(find.text(_notice), findsNothing);
    await wait(tester, 200);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await wait(tester, 2);
    expect(find.text(_notice), findsOneWidget);
    await wait(tester, 10);
  });

  testWidgets(
    'nothing awaited → the wallet is never read while the app just stays open',
    (tester) async {
      creditAfter = 0;
      await pumpApp(tester, awaited: false);
      await wait(tester, 120);
      expect(walletReads, 0);
    },
  );
}
