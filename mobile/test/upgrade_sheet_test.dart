// The upgrade sheet around a payment that is not credited yet: the store's "pending" answer, and
// a completed payment whose pass reaches the wallet late.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snow_village/data/purchase_service.dart';
import 'package:snow_village/data/remote_api.dart';
import 'package:snow_village/l10n/app_localizations.dart';
import 'package:snow_village/scene/geometry.dart';
import 'package:snow_village/screens/village_screen.dart';
import 'package:snow_village/state/providers.dart';
import 'package:snow_village/ui/common.dart';

const _villageId = 'abcdefghjk';
const _installId = '00000000-0000-4000-8000-000000000000';
const _pendingText =
    "Waiting for payment approval. Your pass will be added automatically once it's approved.";

const _dotKey = ValueKey('expand-dot');
const _buyKey = ValueKey('buy-upgrade');
const _useKey = ValueKey('use-credit');
const _pendingKey = ValueKey('purchase-pending');

/// 6 houses → the next step needs a tier 1 pass (snowvillage_big_village).
final _village = {
  'id': _villageId,
  'name': '눈 마을',
  'created_at': '2026-12-01T00:00:00Z',
  'open_halves': 3,
  'houses': <Object>[],
};

class _FakePurchases extends PurchaseService {
  _FakePurchases(super.prefs, this.outcome);

  final PurchaseOutcome outcome;
  int buys = 0;

  @override
  bool get available => true;

  @override
  Future<Package?> tierPackage(String installId, int tier) async =>
      const Package(
        'snowvillage_big_village',
        PackageType.custom,
        StoreProduct(
          'snowvillage_big_village',
          '',
          'Village +3',
          1.99,
          r'$1.99',
          'USD',
        ),
        PresentedOfferingContext('default', null, null),
      );

  @override
  Future<PurchaseOutcome> buy(String installId, Package package) async {
    buys++;
    return outcome;
  }
}

void main() {
  late VillageGeometry geometry;
  late _FakePurchases purchases;

  /// Tier 1 passes in the server wallet.
  var passes = 0;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    geometry = VillageGeometry.fromJson(
      jsonDecode(File('assets/v2/village-geometry.json').readAsStringSync())
          as Map<String, dynamic>,
    );
  });

  Future<void> pumpScreen(WidgetTester tester, PurchaseOutcome outcome) async {
    passes = 0;
    SharedPreferences.setMockInitialValues({
      'snowvill.identity.v1': jsonEncode({
        'installId': _installId,
        'owners': <String, String>{},
        'houses': <String, Object>{},
        'villages': <Object>[],
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    purchases = _FakePurchases(prefs, outcome);
    final api = RemoteApi(
      const RemoteConfig(url: 'https://p.supabase.co', anonKey: 'anon'),
      client: MockClient((req) async {
        final body = switch (req.url.pathSegments.last) {
          'snowvill_get_village' => _village,
          'snowvill_wallet' => {
            'tiers': {'1': passes},
          },
          _ => null,
        };
        return http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
      }),
    );
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          villageGeometryProvider.overrideWith((ref) async => geometry),
          remoteApiProvider.overrideWithValue(api),
          purchaseServiceProvider.overrideWithValue(purchases),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          theme: buildTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: VillageScreen(
            villageId: _villageId,
            today: DateTime(2026, 12, 1, 19),
          ),
        ),
      ),
    );
    const plus = ValueKey('expand-plus');
    for (var k = 0; k < 60 && find.byKey(plus).evaluate().isEmpty; k++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(const Duration(milliseconds: 50));
  }

  Future<void> settle(WidgetTester tester) async {
    for (var k = 0; k < 8; k++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('expand-plus')));
    await settle(tester);
    expect(find.byKey(_buyKey), findsOneWidget);
  }

  Future<void> closeSheet(WidgetTester tester) async {
    Navigator.of(tester.element(find.byKey(_buyKey))).pop();
    await settle(tester);
    expect(find.byKey(_buyKey), findsNothing);
  }

  Future<void> tapBuy(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(_buyKey));
    await tester.pump();
    await tester.tap(find.byKey(_buyKey));
    await settle(tester);
  }

  bool buyEnabled(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byKey(_buyKey)).onPressed != null;

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 6));
  }

  testWidgets('store answers pending: notice, buy blocked, also after reopening, '
      'then the pass arrives while the sheet is open', (tester) async {
    await pumpScreen(tester, PurchaseOutcome.pending);
    await openSheet(tester);
    expect(buyEnabled(tester), isTrue);
    expect(find.byKey(_pendingKey), findsNothing);

    await tapBuy(tester);
    expect(find.text(_pendingText), findsOneWidget);
    expect(buyEnabled(tester), isFalse);
    expect(find.byType(ErrorBox), findsNothing);
    expect(purchases.isPending(_installId, 1), isTrue);

    expect(find.byKey(_dotKey), findsNothing, reason: 'nothing to see yet');
    await closeSheet(tester);
    expect(find.byKey(_dotKey), findsOneWidget, reason: 'payment awaited');
    await openSheet(tester);
    expect(find.byKey(_pendingKey), findsOneWidget);
    expect(buyEnabled(tester), isFalse);

    // The payment is approved and the webhook credits the wallet; no event reaches the app.
    passes = 1;
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    expect(find.byKey(_useKey), findsOneWidget);
    expect(find.byKey(_buyKey), findsNothing);
    expect(find.byKey(_pendingKey), findsNothing);
    expect(purchases.isPending(_installId, 1), isFalse);
    expect(purchases.buys, 1);
    Navigator.of(tester.element(find.byKey(_useKey))).pop();
    await settle(tester);
    expect(find.byKey(_dotKey), findsOneWidget, reason: 'unused pass');
    await unmount(tester);
  });

  testWidgets('the + button: 48 px touch area, no dot when nothing is awaited, '
      'fits a 320 px wide screen', (tester) async {
    await pumpScreen(tester, PurchaseOutcome.cancelled);
    final plus = find.byKey(const ValueKey('expand-plus'));
    expect(tester.getSize(plus), const Size(48, 48));
    expect(find.byKey(_dotKey), findsNothing);
    // 320 × 667: the + row and the sheet's district cards both fit.
    tester.view.physicalSize = const Size(960, 2000);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(tester.getSize(plus), const Size(48, 48));
    purchases.markPending(_installId, 1, DateTime.now());
    await openSheet(tester);
    expect(tester.takeException(), isNull);
    await closeSheet(tester);
    expect(find.byKey(_dotKey), findsOneWidget);
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });

  testWidgets('paid but the pass is late: no second purchase is possible, '
      'then the pass shows up', (tester) async {
    await pumpScreen(tester, PurchaseOutcome.purchased);
    await openSheet(tester);
    await tapBuy(tester);
    // The sheet waits for the wallet (30 reads, 1.5 s apart) and gives up.
    for (var k = 0; k < 32; k++) {
      await tester.pump(const Duration(milliseconds: 1500));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
    }
    await settle(tester);
    expect(find.byKey(_pendingKey), findsOneWidget);
    expect(buyEnabled(tester), isFalse, reason: 'already paid once');
    expect(find.byType(ErrorBox), findsNothing);
    expect(purchases.buys, 1);

    passes = 1;
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    expect(find.byKey(_useKey), findsOneWidget);
    expect(find.byKey(_pendingKey), findsNothing);
    await unmount(tester);
  });

  testWidgets('closing the payment sheet (cancel) leaves no pending notice', (
    tester,
  ) async {
    await pumpScreen(tester, PurchaseOutcome.cancelled);
    await openSheet(tester);
    await tapBuy(tester);
    expect(find.byKey(_pendingKey), findsNothing);
    expect(find.byType(ErrorBox), findsNothing);
    expect(buyEnabled(tester), isTrue);
    expect(purchases.isPending(_installId, 1), isFalse);
    expect(purchases.isChecking(_installId, 1), isTrue);
    await unmount(tester);
  });

  testWidgets('cancel that was really an Ask to Buy request: the pass arriving '
      'later shows up without a restart', (tester) async {
    await pumpScreen(tester, PurchaseOutcome.cancelled);
    await openSheet(tester);
    await tapBuy(tester);
    expect(find.byKey(_useKey), findsNothing);
    passes = 1;
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    expect(find.byKey(_useKey), findsOneWidget);
    expect(purchases.isChecking(_installId, 1), isFalse);
    await unmount(tester);
  });

  testWidgets('an error is not declared a failure: neutral line, buy stays '
      'open, the wallet is still watched', (tester) async {
    await pumpScreen(tester, PurchaseOutcome.failed);
    await openSheet(tester);
    await tapBuy(tester);
    expect(find.byKey(_pendingKey), findsNothing);
    expect(find.byType(ErrorBox), findsNothing);
    expect(
      find.text(
        'Once the payment is confirmed, your pass is added automatically. '
        'You can also try again.',
      ),
      findsOneWidget,
    );
    expect(buyEnabled(tester), isTrue);
    expect(purchases.isChecking(_installId, 1), isTrue);
    passes = 1;
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    expect(find.byKey(_useKey), findsOneWidget);
    await unmount(tester);
  });
}
