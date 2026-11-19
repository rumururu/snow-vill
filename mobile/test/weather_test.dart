import 'package:flutter_test/flutter_test.dart';
import 'package:snow_village/scene/weather.dart';

void main() {
  test(
    'same level all day, same table as the web (src/lib/weather.test.ts)',
    () {
      const table = [
        (2026, 11, 19, 0),
        (2026, 11, 20, 2),
        (2026, 12, 24, 2),
        (2026, 12, 25, 1),
        (2027, 1, 1, 1),
      ];
      for (final (y, m, d, level) in table) {
        expect(snowLevel(DateTime(y, m, d, 0, 5)), level);
        expect(snowLevel(DateTime(y, m, d, 23, 55)), level);
      }
    },
  );

  test('all three levels show up over ten days', () {
    final seen = {
      for (var i = 0; i < 10; i++) snowLevel(DateTime(2026, 12, 1 + i)),
    };
    expect(seen, {0, 1, 2});
  });

  test('flakes are stable and inside the box', () {
    final a = makeFlakes(flakeCount[2], heavy: true);
    final b = makeFlakes(flakeCount[2], heavy: true);
    expect(a.length, 150);
    for (var i = 0; i < a.length; i++) {
      expect(a[i].left, b[i].left);
      expect(a[i].left, inInclusiveRange(0, 1));
    }
  });
}
