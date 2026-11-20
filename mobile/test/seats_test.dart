import 'package:flutter_test/flutter_test.dart';
import 'package:snow_village/data/models.dart';
import 'package:snow_village/ui/common.dart';

void main() {
  test('reads kept lots and leaves them out of what others can claim', () {
    final v = Village.fromJson({
      'id': 'abcdefghjk',
      'name': '자리 마을',
      'created_at': '2026-12-01T00:00:00Z',
      'capacity': 6,
      'open_halves': 3,
      'houses': [
        {
          'id': 'h0',
          'slot': 0,
          'nickname': '주인',
          'style': 'brick',
          'direction': 0,
          'message': '',
          'has_photo': false,
          'created_at': '2026-12-01T00:00:00Z',
        },
      ],
      'seats': [
        {'slot': 1, 'name': '하늘'},
        {'slot': 'x', 'name': 3},
      ],
    });
    expect(v.seats.map((s) => '${s.slot}:${s.name}'), ['1:하늘']);
    expect(v.seatAt(1)?.name, '하늘');
    expect(v.claimableSlots(), isNot(contains(1)));
    expect(v.claimableSlots(1), contains(1));
    expect(v.copyWith(houses: v.houses).seats.length, 1);
  });

  test('opens a pasted personal link on the kept lot', () {
    const msg =
        '하늘, 우리 겨울 마을에 네 자리를 맡아 뒀어 ❄️ 와서 집 지어 줘!\n'
        'https://snow.mkideabox.com/v/?id=abcdefghjk&seat=kkkkkkkk&src=invite_seat';
    expect(parseVillageId(msg), 'abcdefghjk');
    expect(parseSeatCode(msg), 'kkkkkkkk');
    expect(villageRouteFor(msg), '/v/abcdefghjk?seat=kkkkkkkk');
    expect(
      villageRouteFor('https://snow.mkideabox.com/v/?id=abcdefghjk'),
      '/v/abcdefghjk',
    );
    expect(villageRouteFor('abcdefghjk'), '/v/abcdefghjk');
    expect(
      parseSeatCode('https://snow.mkideabox.com/v/?id=abcdefghjk&seat=BAD'),
      isNull,
    );
    expect(villageRouteFor('nope'), isNull);
  });
}
