import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snow_village/data/models.dart';
import 'package:snow_village/screens/village_screen.dart';
import 'package:snow_village/state/coach.dart';
import 'package:snow_village/state/providers.dart';

Village _village(List<(String, int)> houses) => Village.fromJson({
  'id': 'abcdefghjk',
  'name': '안내 마을',
  'created_at': '2026-12-01T00:00:00Z',
  'capacity': 6,
  'open_halves': 3,
  'houses': [
    for (final (id, slot) in houses)
      {
        'id': id,
        'slot': slot,
        'nickname': id,
        'style': 'brick',
        'direction': 0,
        'message': '',
        'has_photo': false,
        'created_at': '2026-12-01T00:00:00Z',
      },
  ],
});

void main() {
  group('village step', () {
    test(
      'a visitor without a house is shown the make-my-house button first',
      () {
        final v = _village([('friend', 0)]);
        expect(
          coachStepFor(v, hasHouse: false, canClaim: true, done: {}),
          CoachStep.claim,
        );
      },
    );

    test('after building: invite, then open a house, then nothing', () {
      final v = _village([('me', 0)]);
      expect(
        coachStepFor(
          v,
          hasHouse: true,
          canClaim: true,
          done: {CoachStep.claim},
        ),
        CoachStep.invite,
      );
      expect(
        coachStepFor(
          v,
          hasHouse: true,
          canClaim: true,
          done: {CoachStep.claim, CoachStep.invite},
        ),
        CoachStep.frame,
      );
      expect(
        coachStepFor(
          v,
          hasHouse: true,
          canClaim: true,
          done: CoachStep.values.toSet(),
        ),
        isNull,
      );
    });

    test(
      'a full village (nothing to claim) goes straight to opening a house',
      () {
        final v = _village([('a', 0), ('b', 1)]);
        expect(
          coachStepFor(v, hasHouse: false, canClaim: false, done: {}),
          CoachStep.frame,
        );
      },
    );

    test('rings a neighbor\'s house before my own, never a blocked one', () {
      final v = _village([('me', 0), ('blocked', 1), ('friend', 2)]);
      expect(coachHouseSlot(v, 'me', {'blocked'}), 2);
      expect(coachHouseSlot(v, 'me', {'blocked', 'friend'}), 0);
      expect(coachHouseSlot(_village([]), null, {}), isNull);
    });
  });

  group('kept on this device', () {
    test(
      'a first visitor starts with every step open; skip ends them all',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        await CoachNotifier.settleForExistingUser(prefs, false);
        final c = ProviderContainer(
          overrides: [prefsProvider.overrideWithValue(prefs)],
        );
        addTearDown(c.dispose);
        expect(c.read(coachProvider), isEmpty);
        c.read(coachProvider.notifier).done(CoachStep.create);
        expect(c.read(coachProvider), {CoachStep.create});
        c.read(coachProvider.notifier).skipAll();
        expect(c.read(coachProvider), CoachStep.values.toSet());
        expect(
          prefs.getStringList(CoachNotifier.prefsKey)!.toSet(),
          CoachStep.values.map((s) => s.name).toSet(),
        );
      },
    );

    test('someone who used the app before the guide sees no guide', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await CoachNotifier.settleForExistingUser(prefs, true);
      final c = ProviderContainer(
        overrides: [prefsProvider.overrideWithValue(prefs)],
      );
      addTearDown(c.dispose);
      expect(c.read(coachProvider), CoachStep.values.toSet());
    });

    test(
      'a first visitor who opens a village later is still a first visitor',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        await CoachNotifier.settleForExistingUser(prefs, false);
        // Next launch: a village is remembered now, but the guide was already started.
        await CoachNotifier.settleForExistingUser(prefs, true);
        expect(prefs.getStringList(CoachNotifier.prefsKey), isEmpty);
      },
    );
  });
}
