/// Snow Village domain model (mirrors src/lib/village.ts on the web).
///
/// Village = the cathedral plaza + up to 10 districts ("동네") of 6 lots (docs/11-village-expansion-plan.md).
/// Lots of district d are slots d*6 … d*6+5, opened in halves of 3. The free village is district 0;
/// each paid step opens the next half of a district the buyer picks (up to 60 houses).
library;

import 'dart:ui' show Offset;

const int freeCapacity = 6;
const int expansionStep = 3;
const int maxCapacity = 60;
const int districtCount = 10;
const int freeOpenHalves = 0x3;
const int villageNameMax = 20;
const int nicknameMax = 10;
const int messageMax = 60;

/// Store product per price tier (same ids in App Store, Google Play, RevenueCat and the server).
const Map<int, String> tierProduct = {
  1: 'snowvillage_big_village',
  2: 'snowvillage_expand_2',
  3: 'snowvillage_expand_3',
  4: 'snowvillage_expand_4',
};

/// Price tier of the next step for a village of this size (0 = already at the maximum).
int stepTier(int capacity) {
  if (capacity >= maxCapacity) return 0;
  if (capacity <= 6) return 1;
  if (capacity == 9) return 2;
  if (capacity == 12) return 3;
  return 4;
}

int halfOf(int slot) => slot ~/ expansionStep;
bool isHalfOpen(int openHalves, int slot) =>
    slot >= 0 && slot < maxCapacity && (openHalves >> halfOf(slot)) & 1 == 1;

/// 0 = closed, 1 = first half open, 2 = fully open.
int districtState(int openHalves, int district) {
  final bits = (openHalves >> (2 * district)) & 3;
  return bits == 3 ? 2 : (bits != 0 ? 1 : 0);
}

/// openHalves after opening the next half of [district] (same rule as the server), or null when full.
int? openNextHalf(int openHalves, int district) {
  if (district < 0 || district >= districtCount) return null;
  final a = 2 * district;
  if ((openHalves >> a) & 1 == 0) return openHalves | (1 << a);
  if ((openHalves >> (a + 1)) & 1 == 0) return openHalves | (1 << (a + 1));
  return null;
}

int capacityOf(int openHalves) {
  var n = 0;
  for (var b = openHalves; b != 0; b &= b - 1) {
    n++;
  }
  return n * expansionStep;
}

/// Halves in district order up to [capacity] (fallback for older server responses).
int halvesForCapacity(int capacity) {
  final n = (capacity / expansionStep).round().clamp(
    2,
    maxCapacity ~/ expansionStep,
  );
  return (1 << n) - 1;
}

enum HouseStyle {
  wood,
  brick,
  bakery,
  tower,
  gingerbread,
  timber,
  aframe,
  windmill,
  greenhouse,
  sage,
  indigo,
}

/// Types offered when moving in (legacy colourways keep rendering but are not offered).
const pickerStyles = [
  HouseStyle.wood,
  HouseStyle.brick,
  HouseStyle.bakery,
  HouseStyle.tower,
  HouseStyle.gingerbread,
  HouseStyle.timber,
  HouseStyle.aframe,
  HouseStyle.windmill,
  HouseStyle.greenhouse,
];

HouseStyle? houseStyleFrom(String? value) {
  for (final s in HouseStyle.values) {
    if (s.name == value) return s;
  }
  return null;
}

class House {
  const House({
    required this.id,
    required this.slot,
    required this.nickname,
    required this.style,
    required this.direction,
    required this.message,
    required this.hasPhoto,
    required this.createdAt,
    this.gifts = const [],
  });

  final String id;
  final int slot;
  final String nickname;
  final HouseStyle style;

  /// Door direction: 0 front-left, 1 front-right, 2 back-right, 3 back-left.
  final int direction;
  final String message;
  final bool hasPhoto;
  final DateTime createdAt;

  /// Small gifts neighbors left at this door (fixed stickers, no text).
  final List<Gift> gifts;

  factory House.fromJson(Map<String, dynamic> j) {
    final d = (j['direction'] as num?)?.toInt() ?? 0;
    return House(
      id: j['id'] as String,
      slot: (j['slot'] as num).toInt(),
      nickname: j['nickname'] as String,
      style: houseStyleFrom(j['style'] as String?) ?? HouseStyle.wood,
      direction: d >= 0 && d <= 3 ? d : 0,
      message: (j['message'] as String?) ?? '',
      hasPhoto: j['has_photo'] == true,
      createdAt: DateTime.parse(j['created_at'] as String),
      gifts: [
        for (final g in (j['gifts'] as List?) ?? const [])
          if (g is Map &&
              giftKinds.contains(g['kind']) &&
              g['from'] is String &&
              g['from_house'] is String)
            Gift(
              kind: g['kind'] as String,
              from: g['from'] as String,
              fromHouse: g['from_house'] as String,
              at: g['at'] is String
                  ? DateTime.tryParse(g['at'] as String)
                  : null,
            ),
      ],
    );
  }

  House copyWith({bool? hasPhoto, String? nickname, String? message}) => House(
    id: id,
    slot: slot,
    nickname: nickname ?? this.nickname,
    style: style,
    direction: direction,
    message: message ?? this.message,
    hasPhoto: hasPhoto ?? this.hasPhoto,
    createdAt: createdAt,
    gifts: gifts,
  );
}

/// Gift stickers, same as `GIFT_KINDS` / `GIFT_EMOJI` in village.ts.
const giftKinds = ['snowman', 'gift', 'cocoa', 'star'];
const giftEmoji = {'snowman': '⛄', 'gift': '🎁', 'cocoa': '☕', 'star': '⭐'};

class Gift {
  const Gift({
    required this.kind,
    required this.from,
    required this.fromHouse,
    this.at,
  });
  final String kind;
  final String from;
  final String fromHouse;

  /// When it was left (server).
  final DateTime? at;
}

/// Path styles the village owner can pick, one for the whole village. Mirrors `PATH_STYLES` in village.ts.
enum PathStyle { dirt, stones, brick, snow }

PathStyle pathStyleFrom(Object? v) => PathStyle.values.firstWhere(
  (s) => s.name == v,
  orElse: () => PathStyle.dirt,
);

/// Ids of decorations the owner may move (plaza lamps/bench, district decoration). Same rule on the
/// server and the web (`MOVABLE_DECOR_ID`).
final movableDecorId = RegExp(
  r'^(plaza-(lamp-a|lamp-b|bench)|d[0-9]-decor[0-9]{1,2})$',
);

/// Server decor map → only well-formed entries (unknown ids and bad numbers dropped).
Map<String, Offset> cleanDecor(Object? raw) {
  final out = <String, Offset>{};
  if (raw is! Map) return out;
  for (final MapEntry(:key, :value) in raw.entries) {
    if (key is! String || !movableDecorId.hasMatch(key)) continue;
    if (value is! List || value.length != 2) continue;
    final (i, j) = (value[0], value[1]);
    if (i is num && j is num && i.abs() <= 40 && j.abs() <= 40) {
      out[key] = Offset(i.toDouble(), j.toDouble());
    }
  }
  return out;
}

/// Decoration items the owner can add from the look editor: kind → sprite (existing art only).
/// Same table as `ITEM_KINDS` on the web and `snowvill_valid_items` on the server.
const itemSprites = <String, String>{
  'lamp': 'prop_lamp',
  'bench': 'prop_bench',
  'sled': 'decor_sled',
  'snowman_lantern': 'prop_snowman_lantern',
  'bush': 'prop_bush',
  'signpost': 'prop_signpost',
  'fir': 'prop_fir_small',
  'pines': 'prop_pines',
  'rock': 'prop_rock',
};

/// Items per village (free or expanded).
const maxItems = 12;

/// An item the owner placed: [kind] (a key of [itemSprites]) at a ground spot in tiles.
/// On the client its id is `item-<index in the list>`; the id is not stored.
class VillageItem {
  const VillageItem(this.kind, this.at);
  final String kind;
  final Offset at;

  @override
  bool operator ==(Object other) =>
      other is VillageItem && other.kind == kind && other.at == at;

  @override
  int get hashCode => Object.hash(kind, at);
}

/// Client id of the item at [index].
String itemId(int index) => 'item-$index';

/// Index from a client item id (null when [id] is not one).
int? itemIndex(String id) {
  final m = RegExp(r'^item-([0-9]{1,2})$').firstMatch(id);
  return m == null ? null : int.parse(m.group(1)!);
}

/// Server items → only well-formed entries (unknown kinds and bad numbers dropped), at most [maxItems].
List<VillageItem> cleanItems(Object? raw) {
  final out = <VillageItem>[];
  if (raw is! List) return out;
  for (final x in raw) {
    if (out.length >= maxItems) break;
    if (x is! Map) continue;
    final k = x['k'];
    final at = x['at'];
    if (k is! String || !itemSprites.containsKey(k)) continue;
    if (at is! List || at.length != 2) continue;
    final (i, j) = (at[0], at[1]);
    if (i is num && j is num && i.abs() <= 40 && j.abs() <= 40) {
      out.add(VillageItem(k, Offset(i.toDouble(), j.toDouble())));
    }
  }
  return out;
}

class Village {
  const Village({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.houses,
    this.openHalves = freeOpenHalves,
    this.pathStyle = PathStyle.dirt,
    this.decor = const {},
    this.items = const [],
    this.isPrivate = false,
    this.locked = false,
    this.myRole,
    this.myHouseId,
    this.seats = const [],
    this.snowman = Snowman.empty,
  });

  /// The village snowman everyone rolls together.
  final Snowman snowman;

  /// Empty lots the owner keeps for a named friend (the personal link's code is never here).
  final List<Seat> seats;

  /// Private: only the owner, residents and approved members see the houses.
  final bool isPrivate;

  /// Private and this caller may not see it: only [id], [name] and [myRole] are filled in.
  final bool locked;

  /// The signed-in caller's relation: owner | resident | member | pending | null (guest / none).
  final String? myRole;

  /// The signed-in caller's house in this village.
  final String? myHouseId;

  /// One path style for the whole village (owner's choice).
  final PathStyle pathStyle;

  /// Decorations the owner moved: decoration id → ground spot (tiles).
  final Map<String, Offset> decor;

  /// Decoration items the owner placed (at most [maxItems]).
  final List<VillageItem> items;

  final String id;
  final String name;
  final DateTime createdAt;
  final List<House> houses;

  /// Opened district halves (bit 2d = first half of district d, 2d+1 = second half).
  final int openHalves;

  /// 6 (free), then 9, 12, … 60 (= 3 × opened halves).
  int get capacity => capacityOf(openHalves);

  factory Village.fromJson(Map<String, dynamic> j) {
    final open = (j['open_halves'] as num?)?.toInt();
    final cap = (j['capacity'] as num?)?.toInt() ?? freeCapacity;
    final me = j['me'] is Map ? j['me'] as Map : const {};
    return Village(
      id: j['id'] as String,
      name: j['name'] as String,
      // A locked (private) village comes without its date and houses.
      createdAt:
          DateTime.tryParse(j['created_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      isPrivate: j['visibility'] == 'private',
      locked: j['locked'] == true,
      myRole: me['role'] as String?,
      myHouseId: me['house_id'] as String?,
      openHalves: open != null && open > 0 ? open : halvesForCapacity(cap),
      pathStyle: pathStyleFrom(j['path_style']),
      decor: cleanDecor(j['decor']),
      items: cleanItems(j['items']),
      houses:
          ((j['houses'] as List?) ?? const [])
              .map((h) => House.fromJson(h as Map<String, dynamic>))
              .toList()
            ..sort((a, b) => a.slot.compareTo(b.slot)),
      seats: [
        for (final s in (j['seats'] as List?) ?? const [])
          if (s is Map && s['slot'] is num && s['name'] is String)
            Seat(
              (s['slot'] as num).toInt(),
              s['name'] as String,
              since: s['since'] is String
                  ? DateTime.tryParse(s['since'] as String)
                  : null,
            ),
      ],
      snowman: Snowman.fromJson(j['snowman']),
    );
  }

  Village copyWith({
    int? openHalves,
    List<House>? houses,
    PathStyle? pathStyle,
    Map<String, Offset>? decor,
    List<VillageItem>? items,
    bool? isPrivate,
    List<Seat>? seats,
    Snowman? snowman,
  }) => Village(
    id: id,
    name: name,
    createdAt: createdAt,
    houses: houses ?? this.houses,
    openHalves: openHalves ?? this.openHalves,
    pathStyle: pathStyle ?? this.pathStyle,
    decor: decor ?? this.decor,
    items: items ?? this.items,
    isPrivate: isPrivate ?? this.isPrivate,
    locked: locked,
    myRole: myRole,
    myHouseId: myHouseId,
    seats: seats ?? this.seats,
    snowman: snowman ?? this.snowman,
  );

  /// The spot kept for a friend on this lot, if any.
  Seat? seatAt(int slot) {
    for (final s in seats) {
      if (s.slot == slot) return s;
    }
    return null;
  }

  /// Free lots anyone may take: kept lots are left out, except [ownSeat] (the lot kept for this visitor).
  List<int> claimableSlots([int? ownSeat]) => [
    for (final s in freeSlots)
      if (s == ownSeat || seatAt(s) == null) s,
  ];

  House? houseAt(int slot) {
    for (final h in houses) {
      if (h.slot == slot) return h;
    }
    return null;
  }

  bool get isFull => houses.length >= capacity;

  /// How many more houses can move in (capacity minus houses).
  int get remaining => (capacity - houses.length).clamp(0, capacity);

  bool get canUpgrade => capacity < maxCapacity;

  /// Opened lots (slots of opened halves).
  List<int> get openSlots => [
    for (var i = 0; i < maxCapacity; i++)
      if (isHalfOpen(openHalves, i)) i,
  ];

  /// Lots that can be claimed now.
  List<int> get freeSlots {
    if (isFull) return const [];
    final taken = houses.map((h) => h.slot).toSet();
    return [
      for (final s in openSlots)
        if (!taken.contains(s)) s,
    ];
  }

  /// Lots not opened yet.
  List<int> get lockedSlots => [
    for (var i = 0; i < maxCapacity; i++)
      if (!isHalfOpen(openHalves, i)) i,
  ];
}

/// An empty lot the owner keeps for a named friend.
class Seat {
  const Seat(this.slot, this.name, {this.since});
  final int slot;
  final String name;

  /// When the owner kept the lot (server).
  final DateTime? since;
}

/// Rolls needed for each snowman stage (stage = how many of these are reached). Same as the web.
const snowmanSteps = [1, 2, 4, 6, 9];
const snowmanStageMax = 5;

/// 0 = a small snowball … 5 = finished (hat, nose and scarf).
int snowmanStage(int rolls) => snowmanSteps.where((s) => s <= rolls).length;

/// The snowman the residents roll together, once a day each (`snowman` in get_village).
class Snowman {
  const Snowman({this.rolls = 0, this.today = const []});
  static const empty = Snowman();

  final int rolls;

  /// Houses that rolled it today (UTC day): house id and nickname.
  final List<({String house, String name})> today;

  int get stage => snowmanStage(rolls);

  /// Rolls left until it is finished.
  int get left => (snowmanSteps.last - rolls).clamp(0, snowmanSteps.last);

  bool rolledToday(String? houseId) =>
      houseId != null && today.any((t) => t.house == houseId);

  /// Missing (older server or cache) or malformed → nobody has rolled yet.
  factory Snowman.fromJson(Object? raw) {
    if (raw is! Map) return empty;
    final rolls = raw['rolls'];
    return Snowman(
      rolls: rolls is num && rolls > 0 ? rolls.toInt() : 0,
      today: [
        for (final t
            in (raw['today'] is List ? raw['today'] as List : const []))
          if (t is Map && t['house'] is String && t['name'] is String)
            (house: t['house'] as String, name: t['name'] as String),
      ],
    );
  }

  /// After this caller rolled: the server's count, and their house added to today's list.
  Snowman rolledBy(String houseId, String name, {int? rolls}) => Snowman(
    rolls: rolls ?? this.rolls,
    today: rolledToday(houseId)
        ? today
        : [...today, (house: houseId, name: name)],
  );
}
