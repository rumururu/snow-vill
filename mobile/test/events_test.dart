import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snow_village/data/models.dart';
import 'package:snow_village/data/remote_api.dart';
import 'package:snow_village/l10n/app_localizations.dart';
import 'package:snow_village/scene/geometry.dart';
import 'package:snow_village/scene/village_events.dart';
import 'package:snow_village/screens/snowman_sheet.dart';
import 'package:snow_village/screens/village_screen.dart';
import 'package:snow_village/state/providers.dart';
import 'package:snow_village/ui/common.dart';

const _villageId = 'abcdefghjk';
const _myHouse = '11111111-1111-4111-8111-111111111111';
const _otherHouse = '22222222-2222-4222-8222-222222222222';
const _secret = 'claim-secret';

Map<String, dynamic> _house(String id, int slot, String name) => {
  'id': id,
  'slot': slot,
  'nickname': name,
  'style': 'brick',
  'direction': 0,
  'message': '',
  'has_photo': false,
  'created_at': '2026-12-01T00:00:00Z',
};

Map<String, dynamic> _village({Object? snowman}) => {
  'id': _villageId,
  'name': '눈 마을',
  'created_at': '2026-12-01T00:00:00Z',
  'open_halves': 3,
  'houses': [_house(_myHouse, 0, '나'), _house(_otherHouse, 1, '하늘')],
  'snowman': ?snowman,
};

/// Device identity that lives in [_myHouse] by claim secret.
Map<String, Object> _prefsWithHouse() => {
  'snowvill.identity.v1': jsonEncode({
    'installId': '00000000-0000-4000-8000-000000000000',
    'owners': <String, String>{},
    'houses': {
      _villageId: {'houseId': _myHouse, 'secret': _secret},
    },
    'villages': <Object>[],
  }),
};

/// Server stub: get_village returns [village]; roll_snowman answers [roll] and records its arguments.
RemoteApi _api(
  Map<String, dynamic> village, {
  Map<String, dynamic>? roll,
  List<Map<String, dynamic>>? rolls,
}) => RemoteApi(
  const RemoteConfig(url: 'https://p.supabase.co', anonKey: 'anon'),
  client: MockClient((req) async {
    final fn = req.url.pathSegments.last;
    if (fn == 'snowvill_get_village') {
      return http.Response.bytes(utf8.encode(jsonEncode(village)), 200);
    }
    if (fn == 'snowvill_roll_snowman') {
      rolls?.add(jsonDecode(req.body) as Map<String, dynamic>);
      return http.Response.bytes(utf8.encode(jsonEncode(roll)), 200);
    }
    return http.Response('null', 200);
  }),
);

Widget _localized(Widget child) => MaterialApp(
  locale: const Locale('en'),
  theme: buildTheme(),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  test('snowman stage = steps reached (1, 2, 4, 6, 9)', () {
    const rolls = [0, 1, 2, 3, 4, 5, 6, 8, 9, 20];
    expect(rolls.map(snowmanStage), [0, 1, 2, 2, 3, 3, 4, 4, 5, 5]);
    expect(const Snowman(rolls: 3).left, 6);
    expect(const Snowman(rolls: 20).left, 0);
  });

  test('missing or malformed snowman → nobody rolled yet', () {
    final old = Village.fromJson(_village());
    expect(old.snowman.rolls, 0);
    expect(old.snowman.today, isEmpty);
    final v = Village.fromJson(
      _village(
        snowman: {
          'rolls': 4,
          'today': [
            {'house': _otherHouse, 'name': '하늘'},
            {'house': 3, 'name': 'bad'},
          ],
        },
      ),
    );
    expect(v.snowman.rolls, 4);
    expect(v.snowman.stage, 3);
    expect(v.snowman.today.map((t) => t.name), ['하늘']);
    expect(v.copyWith(houses: v.houses).snowman.rolls, 4);
  });

  test('seasonal buttons by local date', () {
    ({bool bell, bool fireworks}) on(int y, int m, int d) =>
        seasonalEvents(DateTime(y, m, d, 20));
    expect(on(2026, 12, 23), (bell: false, fireworks: false));
    expect(on(2026, 12, 24), (bell: true, fireworks: false));
    expect(on(2026, 12, 25), (bell: true, fireworks: false));
    expect(on(2026, 12, 31), (bell: false, fireworks: true));
    expect(on(2027, 1, 1), (bell: false, fireworks: true));
    expect(on(2027, 1, 2), (bell: false, fireworks: false));
  });

  group('snowman sheet button', () {
    const today = Snowman(rolls: 3, today: [(house: _otherHouse, name: '하늘')]);

    Future<FilledButton> pumpSheet(
      WidgetTester tester,
      Snowman s,
      String? me,
    ) async {
      await tester.pumpWidget(
        _localized(
          SnowmanSheet(snowman: s, myHouseId: me, onRoll: () async => true),
        ),
      );
      return tester.widget<FilledButton>(
        find.byKey(const ValueKey('snowman-roll')),
      );
    }

    testWidgets('has a house and has not rolled → roll', (tester) async {
      final b = await pumpSheet(tester, today, _myHouse);
      expect(b.onPressed, isNotNull);
      expect(find.text('Roll the snowball'), findsOneWidget);
      expect(find.text('Rolled 3 times · 6 more to finish'), findsOneWidget);
      expect(find.text('Rolled today: 하늘'), findsOneWidget);
    });

    testWidgets('their house rolled today → disabled, rolled', (tester) async {
      final b = await pumpSheet(tester, today, _otherHouse);
      expect(b.onPressed, isNull);
      expect(
        find.text('You rolled it today · Come back tomorrow'),
        findsOneWidget,
      );
    });

    testWidgets('no house → disabled, move in', (tester) async {
      final b = await pumpSheet(tester, const Snowman(), null);
      expect(b.onPressed, isNull);
      expect(find.text('Move in to help roll it'), findsOneWidget);
      expect(find.text('Nobody has rolled it yet today'), findsOneWidget);
    });

    testWidgets('finished and blocked names hidden', (tester) async {
      await tester.pumpWidget(
        _localized(
          SnowmanSheet(
            snowman: const Snowman(
              rolls: 9,
              today: [(house: _otherHouse, name: '하늘')],
            ),
            myHouseId: _myHouse,
            blocked: const {_otherHouse},
            onRoll: () async => true,
          ),
        ),
      );
      expect(
        find.text('The snowman is finished! ⛄ Rolled 9 times so far'),
        findsOneWidget,
      );
      expect(find.text('Nobody has rolled it yet today'), findsOneWidget);
      // The finished snowman is the stage-5 painting.
      final img = tester.widget<Image>(
        find.descendant(
          of: find.byKey(const ValueKey('snowman-preview')),
          matching: find.byType(Image),
        ),
      );
      expect(
        (img.image as AssetImage).assetName,
        'assets/v2/prop/snowman_s5.webp',
      );
    });
  });

  test('every snowman stage has a bundled sprite sharing one anchor', () {
    final geo =
        jsonDecode(File('assets/v2/village-geometry.json').readAsStringSync())
            as Map<String, dynamic>;
    final sprites = geo['sprites'] as Map<String, dynamic>;
    final done = sprites[snowmanSprite(5)] as Map<String, dynamic>;
    for (var k = 0; k <= 5; k++) {
      final sp = sprites[snowmanSprite(k)] as Map<String, dynamic>;
      expect(File(snowmanAsset(k)).existsSync(), isTrue, reason: 'stage $k');
      expect(assetOf(sp['src'] as String), snowmanAsset(k));
      expect(sp['anchor'], done['anchor']);
      expect(sp['tileWidth'], done['tileWidth']);
    }
    expect(snowmanSprite(9), 'snowman_s5');
  });

  group('rolling the snowman', () {
    Future<(ProviderContainer, VillageNotifier)> setUp(
      Map<String, dynamic> roll,
      List<Map<String, dynamic>> calls,
    ) async {
      SharedPreferences.setMockInitialValues(_prefsWithHouse());
      final prefs = await SharedPreferences.getInstance();
      final c = ProviderContainer(
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          remoteApiProvider.overrideWithValue(
            _api(
              _village(
                snowman: {
                  'rolls': 3,
                  'today': [
                    {'house': _otherHouse, 'name': '하늘'},
                  ],
                },
              ),
              roll: roll,
              rolls: calls,
            ),
          ),
        ],
      );
      c.listen(villageProvider(_villageId), (_, _) {});
      await c.read(villageProvider(_villageId).future);
      return (c, c.read(villageProvider(_villageId).notifier));
    }

    test(
      'success updates the count and adds me to today, without a reload',
      () async {
        final calls = <Map<String, dynamic>>[];
        final (c, n) = await setUp({
          'ok': true,
          'reason': null,
          'rolls': 4,
        }, calls);
        addTearDown(c.dispose);
        final r = await n.rollSnowman();
        expect(r.ok, isTrue);
        expect(calls.single, {
          'p_install_id': '00000000-0000-4000-8000-000000000000',
          'p_village_id': _villageId,
          'p_secret': _secret,
        });
        final s = c.read(villageProvider(_villageId)).value!.snowman;
        expect(s.rolls, 4);
        expect(s.stage, 3);
        expect(s.rolledToday(_myHouse), isTrue);
        expect(s.today.map((t) => t.name), ['하늘', '나']);
        expect(snowmanAction(s, _myHouse), SnowmanAction.rolled);
      },
    );

    test('ALREADY_TODAY just marks me as rolled', () async {
      final (c, n) = await setUp({
        'ok': false,
        'reason': 'ALREADY_TODAY',
        'rolls': 3,
      }, []);
      addTearDown(c.dispose);
      expect((await n.rollSnowman()).ok, isTrue);
      final s = c.read(villageProvider(_villageId)).value!.snowman;
      expect(s.rolls, 3);
      expect(snowmanAction(s, _myHouse), SnowmanAction.rolled);
    });

    test(
      'NOT_RESIDENT fails with snowman.failed and changes nothing',
      () async {
        final (c, n) = await setUp({
          'ok': false,
          'reason': 'NOT_RESIDENT',
          'rolls': 3,
        }, []);
        addTearDown(c.dispose);
        final r = await n.rollSnowman();
        expect(r.error, 'snowmanFailed');
        final s = c.read(villageProvider(_villageId)).value!.snowman;
        expect(s.rolledToday(_myHouse), isFalse);
      },
    );
  });

  test('deep night is remembered on the device', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final a = ProviderContainer(
      overrides: [prefsProvider.overrideWithValue(prefs)],
    );
    addTearDown(a.dispose);
    expect(a.read(deepNightProvider), isFalse);
    a.read(deepNightProvider.notifier).toggle();
    expect(a.read(deepNightProvider), isTrue);
    expect(prefs.getBool('snowvill.night.v1'), isTrue);
    final b = ProviderContainer(
      overrides: [prefsProvider.overrideWithValue(prefs)],
    );
    addTearDown(b.dispose);
    expect(b.read(deepNightProvider), isTrue);
    b.read(deepNightProvider.notifier).toggle();
    expect(prefs.getBool('snowvill.night.v1'), isFalse);
  });

  group('village screen', () {
    // Loaded once outside the fake-async test zone (a cached asset future from an earlier test never completes).
    late VillageGeometry geometry;
    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      geometry = VillageGeometry.fromJson(
        jsonDecode(File('assets/v2/village-geometry.json').readAsStringSync())
            as Map<String, dynamic>,
      );
    });

    Future<SharedPreferences> pumpScreen(
      WidgetTester tester,
      DateTime today, {
      Map<String, dynamic>? roll,
    }) async {
      SharedPreferences.setMockInitialValues(_prefsWithHouse());
      final prefs = await SharedPreferences.getInstance();
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            prefsProvider.overrideWithValue(prefs),
            villageGeometryProvider.overrideWith((ref) async => geometry),
            remoteApiProvider.overrideWithValue(
              _api(_village(snowman: {'rolls': 1, 'today': []}), roll: roll),
            ),
          ],
          child: _localized(VillageScreen(villageId: _villageId, today: today)),
        ),
      );
      // Geometry JSON, village fetch and images.
      for (var k = 0; k < 60; k++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 50));
        if (find.byKey(const ValueKey('event-snow')).evaluate().isNotEmpty) {
          break;
        }
      }
      // The camera fits the village one frame after the first layout.
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      return prefs;
    }

    Future<void> unmount(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    }

    testWidgets('event buttons by date; night toggle saves', (tester) async {
      final prefs = await pumpScreen(tester, DateTime(2026, 12, 24, 19));
      expect(find.byKey(const ValueKey('event-snow')), findsOneWidget);
      expect(find.byKey(const ValueKey('event-night')), findsOneWidget);
      expect(find.byKey(const ValueKey('event-bell')), findsOneWidget);
      expect(find.byKey(const ValueKey('event-fireworks')), findsNothing);
      expect(find.byKey(const ValueKey('snowman')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('event-night')));
      await tester.pump(const Duration(milliseconds: 700));
      expect(prefs.getBool('snowvill.night.v1'), isTrue);
      expect(find.bySemanticsLabel('Back to evening'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('event-snow')));
      await tester.tap(find.byKey(const ValueKey('event-bell')));
      await tester.pump(const Duration(seconds: 1));
      await unmount(tester);
    });

    testWidgets('no seasonal buttons on Dec 23', (tester) async {
      await pumpScreen(tester, DateTime(2026, 12, 23, 19));
      expect(find.byKey(const ValueKey('event-snow')), findsOneWidget);
      expect(find.byKey(const ValueKey('event-bell')), findsNothing);
      expect(find.byKey(const ValueKey('event-fireworks')), findsNothing);
      await unmount(tester);
    });

    testWidgets('tap the snowman, roll it, the sheet updates', (tester) async {
      await pumpScreen(
        tester,
        DateTime(2027, 1, 1, 19),
        roll: {'ok': true, 'reason': null, 'rolls': 2},
      );
      expect(find.byKey(const ValueKey('event-fireworks')), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('snowman')),
        warnIfMissed: false,
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byKey(const ValueKey('snowman-sheet')), findsOneWidget);
      expect(find.text('Rolled 1 time · 8 more to finish'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.ensureVisible(find.byKey(const ValueKey('snowman-roll')));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byKey(const ValueKey('snowman-roll')));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('Rolled 2 times · 7 more to finish'), findsOneWidget);
      expect(find.text('Rolled today: 나'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const ValueKey('snowman-roll')))
            .onPressed,
        isNull,
      );
      await unmount(tester);
    });

    testWidgets(
      'long-press a neighbor\'s house knocks without opening the sheet',
      (tester) async {
        await pumpScreen(tester, DateTime(2026, 12, 1, 19));
        await tester.longPress(
          find.byKey(const ValueKey('slot-1')),
          warnIfMissed: false,
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Knock knock!'), findsOneWidget);
        expect(find.byKey(const ValueKey('knock')), findsNothing);
        await tester.pump(const Duration(seconds: 2));
        expect(find.text('Knock knock!'), findsNothing);
        await unmount(tester);
      },
    );
  });
}
