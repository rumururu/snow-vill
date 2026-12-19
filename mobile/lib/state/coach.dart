import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers.dart';

/// First-visit guide: each step rings the one thing to tap next on the real screen.
/// A step ends when the person does that thing; "skip" ends them all. Kept on this device.
enum CoachStep {
  /// Home with no village yet: the create button.
  create,

  /// In a village without my house: the make-my-house button.
  claim,

  /// My house is built: the invite button.
  invite,

  /// A house on the map: tap it to open its photo frame.
  frame,
}

class CoachNotifier extends Notifier<Set<CoachStep>> {
  static const prefsKey = 'snowvill.coach.v1';

  /// Before the app first reads the guide: someone who already used the app before the guide existed
  /// (villages remembered on this device) is not a first visitor, so the guide starts finished.
  static Future<void> settleForExistingUser(
    SharedPreferences prefs,
    bool hasVillages,
  ) async {
    if (prefs.containsKey(prefsKey)) return;
    // A first visitor gets an empty list now, so villages opened later do not make them look like an old user.
    await prefs.setStringList(prefsKey, [
      if (hasVillages)
        for (final s in CoachStep.values) s.name,
    ]);
  }

  @override
  Set<CoachStep> build() {
    final saved = ref.watch(prefsProvider).getStringList(prefsKey) ?? const [];
    return {
      for (final s in CoachStep.values)
        if (saved.contains(s.name)) s,
    };
  }

  void done(CoachStep step) {
    if (state.contains(step)) return;
    _save({...state, step});
  }

  void skipAll() => _save(CoachStep.values.toSet());

  void _save(Set<CoachStep> next) {
    state = next;
    ref.read(prefsProvider).setStringList(prefsKey, [
      for (final s in next) s.name,
    ]);
  }
}

final coachProvider = NotifierProvider<CoachNotifier, Set<CoachStep>>(
  CoachNotifier.new,
);
