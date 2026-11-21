import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snow_village/data/models.dart';
import 'package:snow_village/data/neighbors.dart';
import 'package:snow_village/l10n/app_localizations_ko.dart';
import 'package:snow_village/screens/village_screen.dart';

void main() {
  House h(String id, DateTime at, [List<Gift> gifts = const []]) => House(
    id: id,
    slot: 0,
    nickname: id,
    style: HouseStyle.wood,
    direction: 0,
    message: '',
    hasPhoto: false,
    createdAt: at,
    gifts: gifts,
  );
  Village v(List<House> houses) => Village(
    id: 'abcdefghjk',
    name: '마을',
    createdAt: DateTime.utc(2026, 12),
    houses: houses,
  );

  test(
    'quiet on the first visit, then lists other people\'s new houses oldest first, once',
    () async {
      SharedPreferences.setMockInitialValues({});
      final seen = SeenStore(await SharedPreferences.getInstance());
      final mine = h('mine', DateTime.utc(2026, 12, 1, 1));
      expect(
        seen.takeNews(v([mine]), 'mine', DateTime.utc(2026, 12, 1, 2)).isEmpty,
        isTrue,
      );
      final later = v([
        mine,
        h('b', DateTime.utc(2026, 12, 2)),
        h('a', DateTime.utc(2026, 12, 1, 5)),
      ]);
      expect(
        seen
            .takeNews(later, 'mine', DateTime.utc(2026, 12, 3))
            .houses
            .map((x) => x.id),
        ['a', 'b'],
      );
      expect(
        seen.takeNews(later, 'mine', DateTime.utc(2026, 12, 3, 0, 1)).isEmpty,
        isTrue,
      );
    },
  );

  test('counts only gifts at my door left after the last visit', () async {
    SharedPreferences.setMockInitialValues({});
    final seen = SeenStore(await SharedPreferences.getInstance());
    Gift g(String from, DateTime at) =>
        Gift(kind: 'cocoa', from: from, fromHouse: from, at: at);
    seen.takeNews(
      v([h('mine', DateTime.utc(2026, 12, 1, 1))]),
      'mine',
      DateTime.utc(2026, 12, 2),
    );
    final later = v([
      h('mine', DateTime.utc(2026, 12, 1, 1), [
        g('a', DateTime.utc(2026, 12, 1, 12)),
        g('b', DateTime.utc(2026, 12, 2, 3)),
        g('c', DateTime.utc(2026, 12, 2, 4)),
      ]),
      h('a', DateTime.utc(2026, 11, 30), [
        g('mine', DateTime.utc(2026, 12, 2, 5)),
      ]),
    ]);
    final n = seen.takeNews(later, 'mine', DateTime.utc(2026, 12, 3));
    expect(n.houses, isEmpty);
    expect(n.gifts, 2);
  });

  test('news lines name neighbors, count blocked ones and gifts', () {
    final l = AppLocalizationsKo();
    final t = DateTime.utc(2026, 12, 2);
    expect(newsParts(l, VillageNews([h('하늘', t)], 0), const {}), [
      '하늘님이 새로 입주했어요',
    ]);
    expect(newsParts(l, VillageNews([h('하늘', t), h('바다', t)], 2), const {}), [
      '하늘님, 바다님이 새로 입주했어요',
      '내 집 앞에 새 선물 2개',
    ]);
    expect(
      newsParts(
        l,
        VillageNews([h('하늘', t), h('바다', t), h('별', t)], 0),
        const {},
      ),
      ['하늘님 외 2명이 새로 입주했어요'],
    );
    expect(newsParts(l, VillageNews([h('x', t)], 0), const {'x'}), [
      '새 이웃 1명이 입주했어요!',
    ]);
  });

  test('days since a spot was kept are local calendar days', () {
    expect(
      daysSince(DateTime(2026, 12, 3, 0, 30), DateTime(2026, 12, 3, 23)),
      0,
    );
    expect(
      daysSince(DateTime(2026, 12, 1, 23, 30), DateTime(2026, 12, 3, 0, 10)),
      2,
    );
  });
}
