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

  /// News since the last visit (other people's new houses oldest first, new gifts at my door); then marks
  /// the village seen. Empty on a first visit.
  VillageNews takeNews(Village v, String? myHouseId, DateTime now) {
    final since = DateTime.tryParse(_read()[v.id] ?? '');
    markSeen(v.id, now);
    if (since == null) return const VillageNews([], 0);
    final houses =
        v.houses
            .where((h) => h.id != myHouseId && h.createdAt.isAfter(since))
            .toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final mine = v.houses.where((h) => h.id == myHouseId).firstOrNull;
    final gifts = (mine?.gifts ?? const <Gift>[])
        .where((g) => g.at != null && g.at!.isAfter(since))
        .length;
    return VillageNews(houses, gifts);
  }
}

/// What happened while this device was away.
class VillageNews {
  const VillageNews(this.houses, this.gifts);
  final List<House> houses;
  final int gifts;
  bool get isEmpty => houses.isEmpty && gifts == 0;
}

/// Whole local calendar days since [t] (0 = today).
int daysSince(DateTime t, DateTime now) {
  final a = t.toLocal();
  final b = now.toLocal();
  final d = DateTime.utc(
    b.year,
    b.month,
    b.day,
  ).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
  return d < 0 ? 0 : d;
}
