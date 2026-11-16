import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// Per-device "last looked at this village" times, so a returning owner or neighbor hears who moved in
/// (same rule as the web, src/lib/neighbors.ts).
class SeenStore {
  SeenStore(this._prefs);
  final SharedPreferences _prefs;
  static const key = 'snowvill.seen.v1';

  Map<String, String> _read() {
    try {
      return Map<String, String>.from(
        jsonDecode(_prefs.getString(key) ?? '{}') as Map,
      );
    } catch (_) {
      return {};
    }
  }

  void markSeen(String villageId, DateTime now) {
    final seen = _read()..remove(villageId);
    seen[villageId] = now.toUtc().toIso8601String();
    final kept = seen.entries.toList();
    _prefs.setString(
      key,
      jsonEncode(
        Map.fromEntries(kept.skip(kept.length > 100 ? kept.length - 100 : 0)),
      ),
    );
  }

  /// Houses other than mine that moved in since the last visit; then marks the village seen. 0 on a first visit.
  int takeNewNeighbors(Village v, String? myHouseId, DateTime now) {
    final since = DateTime.tryParse(_read()[v.id] ?? '');
    markSeen(v.id, now);
    if (since == null) return 0;
    return v.houses
        .where((h) => h.id != myHouseId && h.createdAt.isAfter(since))
        .length;
  }
}
