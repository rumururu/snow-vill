import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snow_village/data/models.dart';
import 'package:snow_village/data/neighbors.dart';

void main() {
  House h(String id, DateTime at) =>
      House(id: id, slot: 0, nickname: id, style: HouseStyle.wood, direction: 0, message: '', hasPhoto: false, createdAt: at);
  Village v(List<House> houses) => Village(id: 'abcdefghjk', name: '마을', createdAt: DateTime.utc(2026, 12), houses: houses);

  test('quiet on the first visit, then counts other people\'s new houses once', () async {
    SharedPreferences.setMockInitialValues({});
    final seen = SeenStore(await SharedPreferences.getInstance());
    final mine = h('mine', DateTime.utc(2026, 12, 1, 1));
    expect(seen.takeNewNeighbors(v([mine]), 'mine', DateTime.utc(2026, 12, 1, 2)), 0);
    final later = v([mine, h('a', DateTime.utc(2026, 12, 1, 5)), h('b', DateTime.utc(2026, 12, 2))]);
    expect(seen.takeNewNeighbors(later, 'mine', DateTime.utc(2026, 12, 3)), 2);
    expect(seen.takeNewNeighbors(later, 'mine', DateTime.utc(2026, 12, 3, 0, 1)), 0);
  });
}
