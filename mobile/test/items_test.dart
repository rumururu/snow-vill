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
import 'package:snow_village/screens/village_screen.dart';
import 'package:snow_village/state/providers.dart';
import 'package:snow_village/ui/common.dart';

const _villageId = 'abcdefghjk';
const _installId = '00000000-0000-4000-8000-000000000000';

/// A free (6-house) village with one house; [items] as the server sends them.
Map<String, dynamic> _village({List<Object?> items = const []}) => {
  'id': _villageId,
  'name': '눈 마을',
  'created_at': '2026-12-01T00:00:00Z',
  'open_halves': 3,
  'path_style': 'dirt',
  'decor': <String, Object>{},
  'items': items,
  'houses': [
    {
      'id': '11111111-1111-4111-8111-111111111111',
      'slot': 0,
      'nickname': '나',
      'style': 'brick',
      'direction': 0,
      'message': '',
      'has_photo': false,
      'created_at': '2026-12-01T00:00:00Z',
    },
  ],
};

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
  final g = VillageGeometry.fromJson(
    jsonDecode(File('assets/v2/village-geometry.json').readAsStringSync())
        as Map<String, dynamic>,
  );

  test('every item sprite is bundled', () {
    for (final s in itemSprites.values) {
      expect(g.sprites[s], isNotNull, reason: s);
      expect(File(g.sprites[s]!.asset).existsSync(), isTrue, reason: s);
    }
  });

  test('server items: unknown kinds, bad spots and extras dropped', () {
    final v = Village.fromJson(
      _village(
        items: [
          {
            'k': 'lamp',
            'at': [7.5, 4.5],
          },
          {
            'k': 'dragon',
            'at': [1, 1],
          },
          {
            'k': 'rock',
            'at': [99, 1],
          },
          {'k': 'bench'},
          for (var k = 0; k < 20; k++)
            {
              'k': 'bush',
              'at': [k, 0],
            },
        ],
      ),
    );
    expect(v.items.first, const VillageItem('lamp', Offset(7.5, 4.5)));
    expect(v.items, hasLength(maxItems));
    expect(v.items.skip(1).every((it) => it.kind == 'bush'), isTrue);
    expect(Village.fromJson(_village()).items, isEmpty);
    expect(v.copyWith(houses: v.houses).items, hasLength(maxItems));
    expect(itemIndex('item-3'), 3);
    expect(itemIndex('d0-decor1'), isNull);
  });

  test('free village: 12 items find free spots around district 0', () {
    const open = 3;
    final items = <VillageItem>[];
    final d0 = g.districts[0];
    for (var k = 0; k < maxItems; k++) {
      final at = g.freeItemSpot(open, const {}, items);
      expect(at, isNotNull, reason: 'item $k');
      expect(g.itemSpotOk(open, const {}, items, items.length, at!), isTrue);
      expect(
        (at - Offset(d0.i, d0.j)).distance,
        lessThan(g.districtRadius + g.hullMargin),
      );
      items.add(VillageItem(itemSprites.keys.elementAt(k % 9), at));
    }
    // All placed items are drawn on the map, at ground level (no plaza yet).
    final placed = g.placedItems(open, items);
    expect(placed.map((f) => f.id), [
      for (var k = 0; k < maxItems; k++) 'item-$k',
    ]);
    expect(placed.every((f) => f.z == 0), isTrue);
    expect(
      g
          .facilitiesFor(open, const {}, items)
          .where((f) => f.id.startsWith('item-')),
      hasLength(maxItems),
    );
    // Items keep apart from each other and from the decorations.
    expect(g.itemSpotOk(open, const {}, items, 0, items[1].at), isFalse);
    final decor = g.movableDecor(open).first;
    expect(
      g.decorSpotOk(open, const {}, decor.id, items[0].at, items),
      isFalse,
    );
    // Not on a lot, a path or the landmark.
    expect(
      g.itemSpotOk(
        open,
        const {},
        const [],
        0,
        Offset(g.lots[0].i, g.lots[0].j),
      ),
      isFalse,
    );
    expect(
      g.itemSpotOk(open, const {}, const [], 0, Offset(d0.i, d0.j)),
      isFalse,
    );
    // An item outside the opened village is not drawn.
    expect(
      g.placedItems(open, const [VillageItem('rock', Offset(-14, -14))]),
      isEmpty,
    );
  });

  test('expanded village: items may stand on the plaza at plaza height', () {
    const open = 3 | (1 << 2);
    expect(plazaShown(open), isTrue);
    final at = g.freeItemSpot(open, const {}, const []);
    expect(at, isNotNull);
    expect(g.itemSpotOk(open, const {}, const [], 0, at!), isTrue);
    const onPlaza = Offset(1, 2.4);
    expect(g.itemSpotOk(open, const {}, const [], 0, onPlaza), isTrue);
    expect(g.itemZ(open, onPlaza), g.plazaArea.z);
    // Not on the cathedral.
    expect(
      g.itemSpotOk(open, const {}, const [], 0, const Offset(-0.9, -0.9)),
      isFalse,
    );
  });

  group('look editor items', () {
    late VillageGeometry geometry;
    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      geometry = g;
    });

    Future<List<Map<String, dynamic>>> pumpScreen(WidgetTester tester) async {
      final calls = <Map<String, dynamic>>[];
      SharedPreferences.setMockInitialValues({
        'snowvill.identity.v1': jsonEncode({
          'installId': _installId,
          'owners': {_villageId: 'owner-secret'},
          'houses': <String, Object>{},
          'villages': <Object>[],
        }),
      });
      final prefs = await SharedPreferences.getInstance();
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final api = RemoteApi(
        const RemoteConfig(url: 'https://p.supabase.co', anonKey: 'anon'),
        client: MockClient((req) async {
          final fn = req.url.pathSegments.last;
          if (fn == 'snowvill_get_village') {
            return http.Response.bytes(
              utf8.encode(jsonEncode(_village())),
              200,
            );
          }
          if (fn == 'snowvill_set_village_look') {
            calls.add(jsonDecode(req.body) as Map<String, dynamic>);
            return http.Response('{"ok": true}', 200);
          }
          return http.Response('null', 200);
        }),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            prefsProvider.overrideWithValue(prefs),
            villageGeometryProvider.overrideWith((ref) async => geometry),
            remoteApiProvider.overrideWithValue(api),
          ],
          child: _localized(
            VillageScreen(
              villageId: _villageId,
              today: DateTime(2026, 12, 1, 19),
            ),
          ),
        ),
      );
      for (var k = 0; k < 60; k++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 50));
        if (find.byKey(const ValueKey('edit-look')).evaluate().isNotEmpty) {
          break;
        }
      }
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      return calls;
    }

    Future<void> tapKey(WidgetTester tester, String key) async {
      final f = find.byKey(ValueKey(key));
      await tester.ensureVisible(f);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(f);
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets('add, limit, remove, reset and save items', (tester) async {
      final calls = await pumpScreen(tester);
      await tapKey(tester, 'edit-look');
      // The palette shows every item in a free village.
      expect(find.byKey(const ValueKey('item-palette')), findsOneWidget);
      expect(find.text('Items 0/12'), findsOneWidget);
      expect(find.byKey(const ValueKey('item-add-lamp')), findsOneWidget);
      expect(find.text('Lamp'), findsOneWidget);

      // Adding one places it on the map, selected, with a handle.
      await tapKey(tester, 'item-add-lamp');
      expect(find.text('Items 1/12'), findsOneWidget);
      expect(find.byKey(const ValueKey('item-handle-0')), findsOneWidget);
      expect(find.byKey(const ValueKey('f-item-0')), findsOneWidget);
      expect(find.byKey(const ValueKey('item-remove')), findsOneWidget);

      // Up to 12, then the palette is disabled with a note.
      for (var k = 1; k < maxItems; k++) {
        await tapKey(tester, 'item-add-bench');
      }
      expect(find.text('Items 12/12'), findsOneWidget);
      expect(find.byKey(const ValueKey('items-full')), findsOneWidget);
      expect(
        tester
            .widget<InkWell>(find.byKey(const ValueKey('item-add-sled')))
            .onTap,
        isNull,
      );
      await tester.tap(
        find.byKey(const ValueKey('item-add-sled')),
        warnIfMissed: false,
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Items 12/12'), findsOneWidget);

      // Remove the selected one (the last added).
      await tapKey(tester, 'item-remove');
      expect(find.text('Items 11/12'), findsOneWidget);
      expect(find.byKey(const ValueKey('items-full')), findsNothing);
      expect(find.byKey(const ValueKey('item-remove')), findsNothing);
      expect(find.byKey(const ValueKey('item-handle-11')), findsNothing);

      // Save sends the items with the path style in one call.
      await tapKey(tester, 'look-save');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(calls, hasLength(1));
      final sent = calls.single;
      expect(sent['p_path_style'], 'dirt');
      final items = sent['p_items'] as List;
      expect(items, hasLength(11));
      expect((items.first as Map)['k'], 'lamp');
      expect((items[1] as Map)['k'], 'bench');
      expect(((items.first as Map)['at'] as List), hasLength(2));
      expect(find.byKey(const ValueKey('look-panel')), findsNothing);
      // The saved items stay on the map.
      expect(find.byKey(const ValueKey('f-item-10')), findsOneWidget);
      // Let the "saved" snackbar go away.
      for (var k = 0; k < 12; k++) {
        await tester.pump(const Duration(milliseconds: 500));
      }

      // Reset removes every item; cancel keeps what was saved.
      await tapKey(tester, 'edit-look');
      expect(find.text('Items 11/12'), findsOneWidget);
      await tapKey(tester, 'reset-decor');
      expect(find.text('Items 0/12'), findsOneWidget);
      expect(find.byKey(const ValueKey('item-handle-0')), findsNothing);
      await tapKey(tester, 'look-cancel');
      expect(find.byKey(const ValueKey('f-item-0')), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    });
  });
}
