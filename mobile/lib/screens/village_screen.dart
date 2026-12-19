import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:purchases_flutter/purchases_flutter.dart' show Package;
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/models.dart';
import '../data/neighbors.dart';
import '../data/photo.dart';
import '../data/purchase_service.dart';
import '../data/validation.dart';
import '../l10n/app_localizations.dart';
import '../scene/geometry.dart' as geo;
import '../scene/village_events.dart';
import '../scene/village_scene.dart';
import '../scene/weather.dart';
import '../state/coach.dart';
import '../state/providers.dart';
import '../ui/coach.dart';
import '../ui/common.dart';
import 'account_sheet.dart';
import 'snowman_sheet.dart';

/// Claim draft kept on the screen so it survives closing the sheet and failed submits.
class _Draft {
  String nickname = '';
  HouseStyle style = HouseStyle.brick;
  int direction = 0;
  int? directionFor; // lot the direction default was taken from
  String message = '';
  Uint8List? photo;
  void reset() {
    nickname = '';
    style = HouseStyle.brick;
    direction = 0;
    directionFor = null;
    message = '';
    photo = null;
  }
}

/// House type label from the shared geometry (10 languages, English fallback).
String styleName(BuildContext context, geo.VillageGeometry? g, HouseStyle s) {
  final lang = Localizations.localeOf(context).languageCode;
  return g?.houseLabel(s, lang) ?? s.name;
}

class VillageScreen extends ConsumerStatefulWidget {
  const VillageScreen({
    super.key,
    required this.villageId,
    this.isNew = false,
    this.seatCode,
    this.today,
  });
  final String villageId;
  final bool isNew;

  /// The viewer's local date for the seasonal buttons (tests); null = now.
  final DateTime? today;

  /// A friend's personal link (`?seat=`): open the lot the owner kept for them.
  final String? seatCode;

  @override
  ConsumerState<VillageScreen> createState() => _VillageScreenState();
}

class _VillageScreenState extends ConsumerState<VillageScreen> {
  final _draft = _Draft();
  int? _ignite;
  bool _firstPromptShown = false;
  String?
  _seenChecked; // village whose news since the last visit was already told
  int _seenHouses = -1;
  bool _pushChecked = false;

  /// Village event buttons: each counter goes up per tap and the map plays the effect once.
  int _snowTaps = 0;
  int _bellTick = 0;
  int _fireworksTick = 0;
  int _snowmanBump = 0;
  int? _knockSlot;
  int _knockTick = 0;

  /// Runs [fn] now and after each later delay in [ms] (haptic patterns).
  void _haptics(Future<void> Function() fn, List<int> ms) {
    for (final d in ms) {
      if (d == 0) {
        fn();
      } else {
        Timer(Duration(milliseconds: d), () => mounted ? fn() : null);
      }
    }
  }

  /// Knock on a neighbor's door (map long-press or the house sheet): smoke puffs and a bubble, two knocks.
  /// Only shown here; nobody is told.
  void _knock(Village v, int slot) {
    final house = v.houseAt(slot);
    final identity = ref.read(identityProvider);
    if (house == null ||
        house.id == myHouseIdIn(identity, v) ||
        identity.blocked.contains(house.id)) {
      return;
    }
    setState(() {
      _knockSlot = slot;
      _knockTick++;
    });
    _haptics(HapticFeedback.heavyImpact, const [0, 150]);
  }

  void _ringBell() {
    setState(() => _bellTick++);
    HapticFeedback.mediumImpact();
  }

  void _fireworks() {
    setState(() => _fireworksTick++);
    _haptics(HapticFeedback.lightImpact, [
      for (final s in Fireworks.burstStart) (s * 1000).round(),
    ]);
  }

  Future<void> _openSnowman(Village v) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => Consumer(
        builder: (context, ref, _) {
          final latest = ref.watch(villageProvider(v.id)).value ?? v;
          final identity = ref.watch(identityProvider);
          final mine = myHouseIdIn(identity, latest);
          return SnowmanSheet(
            snowman: latest.snowman,
            myHouseId: latest.houses.any((h) => h.id == mine) ? mine : null,
            blocked: identity.blocked,
            onRoll: () async {
              final r = await _notifier.rollSnowman();
              if (r.ok && mounted) setState(() => _snowmanBump++);
              return r.ok;
            },
          );
        },
      ),
    );
  }

  List<Widget> _eventButtons(AppLocalizations l, bool deepNight) {
    final season = seasonalEvents(widget.today ?? DateTime.now());
    return [
      EventButton(
        key: const ValueKey('event-snow'),
        emoji: '❄️',
        label: l.eventSnow,
        onTap: () => setState(() => _snowTaps++),
      ),
      EventButton(
        key: const ValueKey('event-night'),
        emoji: deepNight ? '🌅' : '🌙',
        label: deepNight ? l.eventNightOff : l.eventNightOn,
        onTap: () => ref.read(deepNightProvider.notifier).toggle(),
      ),
      if (season.bell)
        EventButton(
          key: const ValueKey('event-bell'),
          emoji: '🔔',
          label: l.eventBell,
          onTap: _ringBell,
        ),
      if (season.fireworks)
        EventButton(
          key: const ValueKey('event-fireworks'),
          emoji: '🎆',
          label: l.eventFireworks,
          onTap: _fireworks,
        ),
    ];
  }

  /// What happened since this device last looked (new houses glow on the map while it shows).
  VillageNews? _news;
  Timer? _newsTimer;

  StreamSubscription<void>? _purchaseChanges;

  @override
  void initState() {
    super.initState();
    // A pass arriving while this screen shows (app root wallet check) lights the + button's dot.
    _purchaseChanges = ref.read(purchaseServiceProvider).changes.listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _purchaseChanges?.cancel();
    _newsTimer?.cancel();
    super.dispose();
  }

  void _closeNews() {
    _newsTimer?.cancel();
    setState(() => _news = null);
  }

  /// The lot kept for this visitor (personal link), once looked up.
  Seat? _seat;
  bool _seatChecked = false;

  /// The visitor's kept lot while the village still has it (taken or released → a plain visit).
  Seat? _activeSeat(Village v) =>
      _seat != null && v.seatAt(_seat!.slot) != null ? _seat : null;

  /// Village look being edited (owner): draft path style, moved decorations, placed items and the
  /// selected item; null = not editing.
  _LookDraft? _look;
  bool _savingLook = false;

  void _startLook(Village v) => setState(
    () => _look = _LookDraft(
      pathStyle: v.pathStyle,
      decor: {...v.decor},
      items: [...v.items],
    ),
  );

  /// Adds one [kind] item at the nearest free spot and selects it.
  void _addItem(geo.VillageGeometry g, Village v, String kind) {
    final look = _look;
    if (look == null || look.items.length >= maxItems) return;
    final at = g.freeItemSpot(v.openHalves, look.decor, look.items);
    if (at == null) {
      showToast(context, AppLocalizations.of(context).itemNoRoom);
      return;
    }
    setState(
      () => _look = look.copyWith(
        items: [...look.items, VillageItem(kind, at)],
        selected: look.items.length,
      ),
    );
  }

  void _removeItem(int index) {
    final look = _look;
    if (look == null || index >= look.items.length) return;
    setState(
      () => _look = look.copyWith(
        items: [...look.items]..removeAt(index),
        selected: null,
      ),
    );
  }

  Future<void> _saveLook() async {
    final look = _look;
    if (look == null) return;
    setState(() => _savingLook = true);
    final r = await _notifier.setLook(look.pathStyle, look.decor, look.items);
    if (!mounted) return;
    setState(() => _savingLook = false);
    final l = AppLocalizations.of(context);
    if (!r.ok) {
      showToast(context, trKey(l, r.error!));
      return;
    }
    setState(() => _look = null);
    showToast(context, l.lookSaved);
  }

  VillageNotifier get _notifier =>
      ref.read(villageProvider(widget.villageId).notifier);

  String _styleLabel(AppLocalizations l, HouseStyle s) =>
      styleName(context, ref.read(villageGeometryProvider).value, s);

  void _onSlot(Village v, int slot) {
    final l = AppLocalizations.of(context);
    final house = v.houseAt(slot);
    if (house != null) {
      _openFrame(v, house);
      return;
    }
    if (v.lockedSlots.contains(slot)) {
      _openUpgrade(v, district: slot ~/ 6);
      return;
    }
    final kept = v.seatAt(slot);
    if (kept != null && slot != _activeSeat(v)?.slot) {
      // The owner manages kept lots from the invite sheet; everyone else is told whose lot it is.
      if (isOwnerOf(ref.read(identityProvider), v)) {
        _openInvite(v);
      } else {
        showToast(context, l.seatReservedFor(kept.name));
      }
      return;
    }
    final mine = myHouseIdIn(ref.read(identityProvider), v);
    if (mine != null && v.houses.any((h) => h.id == mine)) {
      showToast(context, l.alreadyHaveHouse);
      return;
    }
    _openClaim(v, slot);
  }

  /// Personal link: look up the kept lot once and open it with the friend's name filled in.
  Future<void> _openSeat(Village v, String code) async {
    final seat = await _notifier.lookupSeat(code);
    if (!mounted) return;
    if (seat == null) {
      showToast(context, AppLocalizations.of(context).seatGone);
      return;
    }
    setState(() => _seat = seat);
    final latest = ref.read(villageProvider(widget.villageId)).value ?? v;
    _openClaim(latest, seat.slot);
  }

  Future<void> _openClaim(Village v, int slot, {bool intro = false}) async {
    final result = await showModalBottomSheet<Object>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ClaimSheet(
        villageId: v.id,
        slot: slot,
        draft: _draft,
        intro: intro,
        styleLabel: _styleLabel,
        seat: _activeSeat(v)?.slot == slot ? _seat : null,
        seatCode: _activeSeat(v)?.slot == slot ? widget.seatCode : null,
      ),
    );
    if (!mounted || result == null) return;
    final l = AppLocalizations.of(context);
    if (result is int) {
      // Collision: move to another free lot with the same draft.
      final latest = ref.read(villageProvider(widget.villageId)).value;
      if (latest != null) _openClaim(latest, result);
      return;
    }
    final r = result as ({House house, String? photoError});
    ref.read(coachProvider.notifier).done(CoachStep.claim);
    _draft.reset();
    setState(() => _ignite = r.house.slot);
    Timer(
      const Duration(milliseconds: 1200),
      () => mounted ? setState(() => _ignite = null) : null,
    );
    showToast(
      context,
      r.photoError != null
          ? l.photoFailedAfterClaim
          : l.litUp(r.house.nickname),
    );
    // A friend who just moved in: ask once so neighbors' gifts can reach them.
    final latest = ref.read(villageProvider(widget.villageId)).value;
    if (latest != null && !isOwnerOf(ref.read(identityProvider), latest)) {
      Timer(
        const Duration(milliseconds: 1600),
        () => mounted ? _registerPush(latest, ask: true) : null,
      );
    }
  }

  Future<void> _openFrame(Village v, House house) async {
    ref.read(coachProvider.notifier).done(CoachStep.frame);
    final identity = ref.read(identityProvider);
    final result = await showModalBottomSheet<Object>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _FrameSheet(
        villageId: v.id,
        house: house,
        isMine: myHouseIdIn(identity, v) == house.id,
        isOwner: isOwnerOf(identity, v),
        myHouseId: myHouseIdIn(identity, v),
        styleLabel: _styleLabel,
      ),
    );
    if (!mounted) return;
    if (result == _knockResult) {
      final latest = ref.read(villageProvider(widget.villageId)).value ?? v;
      _knock(latest, house.slot);
      return;
    }
    if (result == true) {
      showToast(
        context,
        AppLocalizations.of(context).houseRemoved(house.nickname),
      );
    }
  }

  /// Owner or resident: register for notifications (move-ins for owners, gifts for residents). The system prompt is shown once,
  /// right after the owner closes the invite sheet; otherwise only an already-allowed token is refreshed.
  Future<void> _registerPush(Village v, {required bool ask}) async {
    final api = ref.read(remoteApiProvider);
    final id = ref.read(identityProvider);
    // Owners hear about move-ins, residents about gifts left at their door.
    if (api == null || !(isOwnerOf(id, v) || myHouseIdIn(id, v) != null)) {
      return;
    }
    await ref
        .read(pushServiceProvider)
        .register(
          api: api,
          installId: ref.read(identityProvider).installId,
          lang: Localizations.localeOf(context).languageCode,
          ask: ask,
        );
  }

  Future<void> _openInvite(Village v) async {
    ref.read(coachProvider.notifier).done(CoachStep.invite);
    final l = AppLocalizations.of(context);
    final url = inviteUrl(v.id);
    final weather = switch (snowLevel(DateTime.now())) {
      0 => l.weatherLight,
      1 => l.weatherSteady,
      _ => l.weatherHeavy,
    };
    final keepSeats =
        isOwnerOf(ref.read(identityProvider), v) &&
        !v.isPrivate &&
        ref.read(remoteApiProvider) != null;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (c) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          24 + MediaQuery.of(c).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.inviteTitle,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: SvColors.night,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              key: const ValueKey('weather-line'),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: SvColors.night,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                weather,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: SvColors.ivory,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l.inviteBody(v.remaining),
              style: const TextStyle(color: SvColors.night),
            ),
            const SizedBox(height: 12),
            SelectableText(
              url,
              style: const TextStyle(fontSize: 13, color: SvColors.night),
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const ValueKey('share-invite'),
              onPressed: () => SharePlus.instance.share(
                ShareParams(
                  text: '$weather\n${l.shareText(url)}',
                  subject: v.name,
                ),
              ),
              child: Text(l.shareLink),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: url));
                if (c.mounted) showToast(c, l.linkCopied);
              },
              child: Text(l.copyLink),
            ),
            if (keepSeats) ...[
              const SizedBox(height: 16),
              _KeepSeats(villageId: v.id),
            ],
            const SizedBox(height: 12),
            Text(
              l.inviteNote,
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: SvColors.night.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
    if (mounted) await _registerPush(v, ask: true);
  }

  Future<void> _openUpgrade(Village v, {int? district}) async {
    final g = ref.read(villageGeometryProvider).value;
    if (g == null) return;
    final opened = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) =>
          _UpgradeSheet(village: v, geometry: g, district: district),
    );
    // The + button's dot follows what happened in the sheet (pending payment, unused pass).
    if (mounted) setState(() {});
    if (opened != null && mounted) {
      final lang = Localizations.localeOf(context).languageCode;
      final d = g.districts[opened];
      showToast(
        context,
        AppLocalizations.of(context).districtOpened(d.name(lang)),
      );
    }
  }

  /// The aurora is the only reward left that depends on the number of houses (facilities come with districts).
  ({int remaining, String reward})? _nextMilestone(
    AppLocalizations l,
    geo.VillageGeometry g,
    Village v,
  ) {
    final n = g.auroraMinHouses;
    if (n > v.houses.length && n <= v.capacity) {
      return (remaining: n - v.houses.length, reward: l.decorAurora);
    }
    return null;
  }

  bool _joining = false;

  /// Locked private village: sign in if needed, then ask the owner with a nickname.
  Future<void> _requestJoin() async {
    final l = AppLocalizations.of(context);
    setState(() => _joining = true);
    try {
      if (!await showSignInSheet(context, ref) || !mounted) return;
      await _notifier.refresh(silent: true);
      final v = ref.read(villageProvider(widget.villageId)).value;
      if (!mounted || v == null || !v.locked || v.myRole == 'pending') return;
      final nickname = await _askNickname();
      if (nickname == null || !mounted) return;
      final r = await _notifier.requestJoin(nickname);
      if (mounted && !r.ok) showToast(context, trKey(l, r.error!));
    } finally {
      if (mounted) setState(() => _joining = false);
    }
  }

  Future<String?> _askNickname() {
    final l = AppLocalizations.of(context);
    final controller = TextEditingController();
    String? error;
    return showDialog<String>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setState) => AlertDialog(
          title: Text(l.requestJoin),
          content: TextField(
            key: const ValueKey('join-nickname'),
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l.nickname,
              hintText: l.nicknameHint,
              errorText: error,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: Text(l.cancel),
            ),
            FilledButton(
              key: const ValueKey('join-submit'),
              style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
              onPressed: () {
                final e = nicknameError(controller.text);
                if (e != null) {
                  setState(() => error = trKey(l, e));
                } else {
                  Navigator.pop(c, controller.text);
                }
              },
              child: Text(l.requestJoin),
            ),
          ],
        ),
      ),
    );
  }

  /// Owner: public ⇄ private. Private villages need a signed-in owner (members are accounts).
  Future<void> _togglePrivate(Village v) async {
    final l = AppLocalizations.of(context);
    if (!await showSignInSheet(context, ref) || !mounted) return;
    final r = await _notifier.setPrivate(!v.isPrivate);
    if (mounted && !r.ok) showToast(context, trKey(l, r.error!));
  }

  Future<void> _openMembers(Village v) async {
    ref.invalidate(membersProvider(v.id));
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _MembersSheet(villageId: v.id),
    );
  }

  Future<void> _confirmDelete(Village v) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.deleteConfirmTitle),
        content: Text(l.deleteConfirmBody(v.houses.length)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l.cancel),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: SvColors.danger),
            onPressed: () => Navigator.pop(c, true),
            child: Text(l.deleteButton),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final r = await _notifier.deleteVillage();
    if (!mounted) return;
    if (!r.ok) {
      showToast(context, trKey(l, r.error!));
      return;
    }
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(villageProvider(widget.villageId));
    final geometry = ref.watch(villageGeometryProvider).value;
    final identity = ref.watch(identityProvider);
    final session = ref.watch(sessionProvider);
    final village = async.value;
    final owner = village != null && isOwnerOf(identity, village);
    // Join requests waiting (signed-in owner of a private village).
    final pending = owner && village.isPrivate && session != null
        ? (ref
                  .watch(membersProvider(village.id))
                  .value
                  ?.where((m) => !m.approved)
                  .length ??
              0)
        : 0;

    if (village != null &&
        (owner || myHouseIdIn(identity, village) != null) &&
        !_pushChecked) {
      _pushChecked = true;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => mounted ? _registerPush(village, ask: false) : null,
      );
    }

    // Returning owner/neighbor: who moved in and how many gifts arrived since this device last looked.
    if (village != null &&
        (owner || myHouseIdIn(identity, village) != null) &&
        _seenHouses != village.houses.length) {
      final first = _seenChecked != village.id;
      _seenChecked = village.id;
      _seenHouses = village.houses.length;
      final seen = SeenStore(ref.read(prefsProvider));
      final myId = myHouseIdIn(identity, village);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (!first) return seen.markSeen(village.id, DateTime.now());
        final n = seen.takeNews(village, myId, DateTime.now());
        if (n.isEmpty) return;
        setState(() => _news = n);
        _newsTimer = Timer(
          const Duration(seconds: 20),
          () => mounted ? setState(() => _news = null) : null,
        );
      });
    }

    if (village != null &&
        geometry != null &&
        widget.isNew &&
        !_firstPromptShown) {
      _firstPromptShown = true;
      if (village.houseAt(0) == null &&
          myHouseIdIn(identity, village) == null) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => mounted ? _openClaim(village, 0, intro: true) : null,
        );
      }
    }

    if (village != null &&
        geometry != null &&
        !village.locked &&
        widget.seatCode != null &&
        !_seatChecked) {
      _seatChecked = true;
      if (myHouseIdIn(identity, village) == null) {
        final code = widget.seatCode!;
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => mounted ? _openSeat(village, code) : null,
        );
      }
    }

    Widget body;
    if (village == null && async.isLoading || geometry == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (village == null && async.hasError) {
      body = _Message(
        icon: '📡',
        title: l.loadFailed,
        action: FilledButton(
          onPressed: () => _notifier.refresh(),
          child: Text(l.retry),
        ),
      );
    } else if (village == null) {
      body = _Message(
        icon: '🌨️',
        title: l.notFoundTitle,
        body: l.notFoundBody,
      );
    } else if (village.locked) {
      body = _Message(
        key: const ValueKey('locked-village'),
        icon: '🔒',
        title: l.privateVillage,
        action: village.myRole == 'pending'
            ? Text(
                l.joinPending,
                key: const ValueKey('join-pending'),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: SvColors.night,
                ),
              )
            : FilledButton(
                key: const ValueKey('request-join'),
                onPressed: _joining ? null : () => _requestJoin(),
                child: Text(l.requestJoin),
              ),
      );
    } else {
      final myHouseId = myHouseIdIn(identity, village);
      final myHouse = village.houses
          .where((h) => h.id == myHouseId)
          .firstOrNull;
      final lang = Localizations.localeOf(context).languageCode;
      final coach = _look != null
          ? null
          : coachStepFor(
              village,
              hasHouse: myHouse != null,
              canClaim: village
                  .claimableSlots(_activeSeat(village)?.slot)
                  .isNotEmpty,
              done: ref.watch(coachProvider),
            );
      final coachSlot = coach == CoachStep.frame
          ? coachHouseSlot(village, myHouseId, identity.blocked)
          : null;
      void skipCoach() => ref.read(coachProvider.notifier).skipAll();
      body = Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      l.occupancy(village.houses.length, village.capacity),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: SvColors.night,
                      ),
                    ),
                  ),
                  if (village.canUpgrade)
                    // 48 × 48 touch area around the 32 px circle (it takes the gaps on both sides).
                    Semantics(
                      button: true,
                      label: l.growBig,
                      excludeSemantics: true,
                      child: InkResponse(
                        key: const ValueKey('expand-plus'),
                        radius: 24,
                        onTap: () => _openUpgrade(village),
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Text(
                                  '+',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    height: 1,
                                    color: SvColors.night,
                                  ),
                                ),
                              ),
                              // A payment awaiting approval or a pass not used yet: both are
                              // otherwise only visible inside the sheet.
                              if (ref
                                  .read(purchaseServiceProvider)
                                  .needsAttention(identity.installId))
                                Positioned(
                                  top: 7,
                                  right: 7,
                                  child: Container(
                                    key: const ValueKey('expand-dot'),
                                    width: 11,
                                    height: 11,
                                    decoration: BoxDecoration(
                                      color: SvColors.glow,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: SvColors.night,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      village.isFull
                          ? l.villageComplete
                          : l.freeHouses(village.remaining),
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: SvColors.night.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                  if (isOwnerOf(identity, village) && _look == null)
                    ActionChip(
                      key: const ValueKey('edit-look'),
                      label: Text(l.editLook),
                      onPressed: () => _startLook(village),
                      backgroundColor: Colors.white,
                      side: BorderSide.none,
                      shape: const StadiumBorder(),
                    ),
                ],
              ),
            ),
            if (_nextMilestone(l, geometry, village) case final m?) ...[
              const SizedBox(height: 8),
              Container(
                key: const ValueKey('milestone'),
                margin: const EdgeInsets.symmetric(horizontal: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: SvColors.glow.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  l.milestoneHint(m.remaining, m.reward),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: SvColors.night,
                  ),
                ),
              ),
            ],
            if (_news case final news?) ...[
              const SizedBox(height: 8),
              _NewsBanner(
                parts: newsParts(l, news, identity.blocked),
                onClose: _closeNews,
              ),
            ],
            const SizedBox(height: 10),
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: VillageMapView(
                      key: const ValueKey('village-scene'),
                      coachSlot: coachSlot,
                      geometry: geometry,
                      // Blocked houses keep their house but lose name, message and photo on this device.
                      village: village.copyWith(
                        houses: [
                          for (final h in village.houses)
                            identity.blocked.contains(h.id)
                                ? h.copyWith(
                                    nickname: '',
                                    message: '',
                                    hasPhoto: false,
                                  )
                                : h,
                        ],
                      ),
                      myHouseId: myHouseId,
                      igniteSlot: _ignite,
                      freshIds: {
                        for (final h in _news?.houses ?? const <House>[]) h.id,
                      },
                      onSlotTap: (slot) => _onSlot(village, slot),
                      events: MapEvents(
                        deepNight: ref.watch(deepNightProvider),
                        snowTaps: _snowTaps,
                        bellTick: _bellTick,
                        fireworksTick: _fireworksTick,
                        knockSlot: _knockSlot,
                        knockTick: _knockTick,
                        knockText: l.knockBubble,
                        snowmanStage: village.snowman.stage,
                        snowmanBump: _snowmanBump,
                        snowmanLabel: l.snowmanMapLabel(village.snowman.rolls),
                        onSnowmanTap: () => _openSnowman(village),
                        onHouseLongPress: (slot) => _knock(village, slot),
                        buttons: _look == null
                            ? _eventButtons(l, ref.watch(deepNightProvider))
                            : const [],
                      ),
                      onDistrictTap: (d) => _openUpgrade(village, district: d),
                      slotLabel: (slot, h) => h != null
                          ? (h.nickname.isEmpty
                                ? l.blockedHouse
                                : l.frameTitle(h.nickname))
                          : village.seatAt(slot) != null
                          ? '${slot + 1} · ${l.seatChip(village.seatAt(slot)!.name)}'
                          : '${slot + 1} · ${l.makeMyHouse}',
                      seatLabel: l.seatChip,
                      districtLabel: (d) =>
                          l.lockedDistrict(geometry.districts[d].name(lang)),
                      edit: switch (_look) {
                        final look? => LookEdit(
                          pathStyle: look.pathStyle,
                          decor: look.decor,
                          items: look.items,
                          selectedItem: look.selected,
                          onMove: (id, at) => setState(
                            () => _look = look.copyWith(
                              decor: {...look.decor, id: at},
                            ),
                          ),
                          onMoveItem: (k, at) => setState(
                            () => _look = look.copyWith(
                              items: [
                                for (final (n, it) in look.items.indexed)
                                  n == k ? VillageItem(it.kind, at) : it,
                              ],
                            ),
                          ),
                          onSelectItem: (k) => setState(
                            () => _look = look.copyWith(selected: k),
                          ),
                        ),
                        null => null,
                      },
                    ),
                  ),
                  // Opening a house: the ring is on the map, the line sits at the top (the bottom has the map buttons).
                  if (coach == CoachStep.frame && coachSlot != null)
                    Positioned(
                      left: 8,
                      right: 8,
                      top: 8,
                      child: CoachBubble(text: l.coachFrame, onSkip: skipCoach),
                    ),
                ],
              ),
            ),
            if (_look case final look?) ...[
              const SizedBox(height: 8),
              _LookPanel(
                geometry: geometry,
                pathStyle: look.pathStyle,
                moved: look.decor.length + look.items.length,
                items: look.items.length,
                selectedItem: look.selected,
                saving: _savingLook,
                onPathStyle: (ps) =>
                    setState(() => _look = look.copyWith(pathStyle: ps)),
                onResetDecor: () => setState(
                  () => _look = look.copyWith(
                    decor: const {},
                    items: const [],
                    selected: null,
                  ),
                ),
                onAddItem: (kind) => _addItem(geometry, village, kind),
                onRemoveItem: () {
                  if (look.selected case final k?) _removeItem(k);
                },
                onCancel: () => setState(() => _look = null),
                onSave: _saveLook,
              ),
            ] else ...[
              const SizedBox(height: 8),
              if (async.hasError)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: ErrorBox(l.errNetwork),
                ),
              // A button below to tap next: the line sits right above it, the arrow on that button.
              if (coach == CoachStep.claim || coach == CoachStep.invite)
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 2, 8, 0),
                  child: CoachBubble(
                    text: coach == CoachStep.claim
                        ? l.coachClaim
                        : l.coachInvite,
                    arrowDown: true,
                    // make-my-house (or grow) on the left, invite on the right; invite alone fills the row.
                    arrowAt: coach == CoachStep.claim
                        ? 0.25
                        : village.isFull && !village.canUpgrade
                        ? 0.5
                        : 0.75,
                    onSkip: skipCoach,
                  ),
                )
              else
                const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    if (!village.isFull)
                      Expanded(
                        child: myHouse != null
                            ? OutlinedButton(
                                onPressed: () => _openFrame(village, myHouse),
                                child: Text(
                                  l.myHouse,
                                  textAlign: TextAlign.center,
                                ),
                              )
                            : CoachRing(
                                active: coach == CoachStep.claim,
                                child: FilledButton(
                                  key: const ValueKey('make-house'),
                                  onPressed: () {
                                    final seat = _activeSeat(village);
                                    final free = village.claimableSlots(
                                      seat?.slot,
                                    );
                                    if (free.isEmpty) {
                                      showToast(context, l.errVillageFull);
                                    } else {
                                      _openClaim(
                                        village,
                                        seat?.slot ?? free.first,
                                      );
                                    }
                                  },
                                  child: Text(
                                    l.makeMyHouse,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                      ),
                    if (village.isFull && village.canUpgrade)
                      Expanded(
                        child: FilledButton(
                          key: const ValueKey('grow-big'),
                          style: FilledButton.styleFrom(
                            backgroundColor: SvColors.glow,
                            foregroundColor: SvColors.night,
                          ),
                          onPressed: () => _openUpgrade(village),
                          child: Text(l.growBig, textAlign: TextAlign.center),
                        ),
                      ),
                    if (!village.isFull || village.canUpgrade)
                      const SizedBox(width: 8),
                    Expanded(
                      child: CoachRing(
                        active: coach == CoachStep.invite,
                        child: FilledButton(
                          key: const ValueKey('invite'),
                          onPressed: () => _openInvite(village),
                          child: Text(l.invite, textAlign: TextAlign.center),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (myHouse != null && !owner) ...[
                const SizedBox(height: 6),
                TextButton(
                  key: const ValueKey('own-village'),
                  onPressed: () => context.push('/create'),
                  child: Text(
                    l.newVillageWithFriends,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: SvColors.sky,
        title: Text(
          village?.name ?? '',
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: SvColors.night,
          ),
        ),
        centerTitle: true,
        actions: [
          if (village != null && !village.locked)
            PopupMenuButton<String>(
              key: const ValueKey('village-menu'),
              icon: Badge(
                isLabelVisible: pending > 0,
                label: Text('$pending'),
                backgroundColor: SvColors.danger,
                child: const Icon(Icons.more_vert),
              ),
              onSelected: (v) => switch (v) {
                'grow' => _openUpgrade(village),
                'look' => _startLook(village),
                'private' => _togglePrivate(village),
                'members' => _openMembers(village),
                _ => _confirmDelete(village),
              },
              itemBuilder: (_) => [
                if (owner && _look == null)
                  PopupMenuItem(value: 'look', child: Text(l.editLookMenu)),
                if (owner && signInAvailable(ref))
                  CheckedPopupMenuItem(
                    key: const ValueKey('menu-private'),
                    value: 'private',
                    checked: village.isPrivate,
                    child: Text(l.privateVillage),
                  ),
                if (owner && village.isPrivate && session != null)
                  PopupMenuItem(
                    key: const ValueKey('menu-members'),
                    value: 'members',
                    child: Row(
                      children: [
                        Text(l.members),
                        if (pending > 0) ...[
                          const SizedBox(width: 8),
                          Badge(
                            label: Text('$pending'),
                            backgroundColor: SvColors.danger,
                          ),
                        ],
                      ],
                    ),
                  ),
                // Always reachable (not only at 6/6) so anyone — including app reviewers — can buy it.
                if (village.canUpgrade)
                  PopupMenuItem(
                    key: const ValueKey('menu-grow'),
                    value: 'grow',
                    child: Text(l.growBig),
                  ),
                if (owner)
                  PopupMenuItem(value: 'delete', child: Text(l.deleteVillage)),
              ],
            ),
        ],
      ),
      body: SafeArea(child: body),
    );
  }
}

/// Owner's look editor (replaces the bottom actions while editing): path style, reset, cancel / save.
/// Mirrors `LookEditor` in VillageView.tsx.
class _LookPanel extends StatelessWidget {
  const _LookPanel({
    required this.geometry,
    required this.pathStyle,
    required this.moved,
    required this.items,
    required this.selectedItem,
    required this.saving,
    required this.onPathStyle,
    required this.onResetDecor,
    required this.onAddItem,
    required this.onRemoveItem,
    required this.onCancel,
    required this.onSave,
  });
  final geo.VillageGeometry geometry;
  final PathStyle pathStyle;

  /// Moved decorations plus placed items (what "reset" would undo).
  final int moved;

  /// Placed items and the selected one.
  final int items;
  final int? selectedItem;
  final bool saving;
  final ValueChanged<PathStyle> onPathStyle;
  final VoidCallback onResetDecor;
  final ValueChanged<String> onAddItem;
  final VoidCallback onRemoveItem;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    String label(PathStyle p) => switch (p) {
      PathStyle.dirt => l.pathDirt,
      PathStyle.stones => l.pathStones,
      PathStyle.brick => l.pathBrick,
      PathStyle.snow => l.pathSnow,
    };
    return Padding(
      key: const ValueKey('look-panel'),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                l.pathStyleTitle,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: SvColors.night,
                ),
              ),
              const Spacer(),
              TextButton(
                key: const ValueKey('reset-decor'),
                onPressed: moved == 0 ? null : onResetDecor,
                child: Text(l.resetDecor),
              ),
            ],
          ),
          Row(
            children: [
              for (final p in PathStyle.values) ...[
                if (p != PathStyle.values.first) const SizedBox(width: 6),
                Expanded(
                  child: Semantics(
                    selected: pathStyle == p,
                    child: ChoiceChip(
                      key: ValueKey('path-${p.name}'),
                      label: SizedBox(
                        width: double.infinity,
                        child: Text(label(p), textAlign: TextAlign.center),
                      ),
                      selected: pathStyle == p,
                      showCheckmark: false,
                      onSelected: (_) => onPathStyle(p),
                      selectedColor: SvColors.night,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: pathStyle == p ? SvColors.ivory : SvColors.night,
                      ),
                      side: BorderSide.none,
                      materialTapTargetSize: MaterialTapTargetSize.padded,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                l.itemsTitle(items, maxItems),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: SvColors.night,
                ),
              ),
              const Spacer(),
              if (selectedItem != null)
                TextButton(
                  key: const ValueKey('item-remove'),
                  onPressed: onRemoveItem,
                  child: Text(l.removeItem),
                ),
            ],
          ),
          _ItemPalette(
            geometry: geometry,
            enabled: items < maxItems,
            onAdd: onAddItem,
          ),
          if (items >= maxItems)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l.itemsFull,
                key: const ValueKey('items-full'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: SvColors.night,
                ),
              ),
            ),
          const SizedBox(height: 6),
          Text(
            l.lookHint,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: SvColors.night.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const ValueKey('look-cancel'),
                  onPressed: saving ? null : onCancel,
                  child: Text(l.cancel),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  key: const ValueKey('look-save'),
                  onPressed: saving ? null : onSave,
                  child: Text(saving ? l.savingLook : l.saveLook),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.action,
  });
  final String icon;
  final String title;
  final String? body;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 44)),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: SvColors.night,
            ),
          ),
          if (body != null) ...[
            const SizedBox(height: 8),
            Text(
              body!,
              textAlign: TextAlign.center,
              style: TextStyle(color: SvColors.night.withValues(alpha: 0.7)),
            ),
          ],
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------- claim sheet

class _ClaimSheet extends ConsumerStatefulWidget {
  const _ClaimSheet({
    required this.villageId,
    required this.slot,
    required this.draft,
    required this.intro,
    required this.styleLabel,
    this.seat,
    this.seatCode,
  });
  final String villageId;
  final int slot;
  final _Draft draft;
  final bool intro;

  /// Moving into the lot kept for this friend: the name to start with and the personal link's code.
  final Seat? seat;
  final String? seatCode;
  final String Function(AppLocalizations, HouseStyle) styleLabel;

  @override
  ConsumerState<_ClaimSheet> createState() => _ClaimSheetState();
}

class _ClaimSheetState extends ConsumerState<_ClaimSheet> {
  late final _nick = TextEditingController(
    text: widget.draft.nickname.isEmpty && widget.seat != null
        ? widget.seat!.name
        : widget.draft.nickname,
  );
  late final _msg = TextEditingController(text: widget.draft.message);
  String? _nickError;
  String? _msgError;
  String? _submitError;
  int? _moveTo;
  bool _busy = false;
  bool _photoBusy = false;

  Future<void> _pickPhoto() async {
    setState(() => _photoBusy = true);
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 2048,
        maxHeight: 2048,
      );
      if (file == null) return;
      widget.draft.photo = await preparePhoto(await file.readAsBytes());
      _submitError = null;
    } on PhotoException catch (e) {
      if (mounted) {
        _submitError = trKey(
          AppLocalizations.of(context),
          e.code == 'tooLarge' ? 'errPhotoTooLarge' : 'errPhotoUnsupported',
        );
      }
    } finally {
      if (mounted) setState(() => _photoBusy = false);
    }
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    widget.draft
      ..nickname = _nick.text
      ..message = _msg.text;
    final nErr = nicknameError(_nick.text);
    final mErr = messageError(_msg.text);
    setState(() {
      _nickError = nErr == null ? null : trKey(l, nErr);
      _msgError = mErr == null ? null : trKey(l, mErr);
      _submitError = null;
      _moveTo = null;
    });
    if (nErr != null || mErr != null) return;
    setState(() => _busy = true);
    final r = await ref
        .read(villageProvider(widget.villageId).notifier)
        .claim(
          widget.slot,
          nickname: _nick.text,
          style: widget.draft.style,
          direction: widget.draft.direction,
          message: _msg.text,
          photo: widget.draft.photo,
          seat: widget.seatCode,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    if (r.ok) {
      Navigator.pop(context, r.value);
      return;
    }
    final free =
        ref
            .read(villageProvider(widget.villageId))
            .value
            ?.claimableSlots(widget.seat?.slot)
            .where((s) => s != widget.slot)
            .toList() ??
        [];
    setState(() {
      _submitError = trKey(l, r.error!);
      _moveTo =
          (r.error == 'errSlotTaken' || r.error == 'errSeatReserved') &&
              free.isNotEmpty
          ? free.first
          : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final geometry = ref.watch(villageGeometryProvider).value;
    final d = widget.draft;
    // New lot → the door faces the district's centre by default (the friend can change it).
    if (geometry != null && d.directionFor != widget.slot) {
      d.directionFor = widget.slot;
      d.direction = geometry.lots[widget.slot].facing;
    }
    Widget houseImage(HouseStyle style, int direction, double height) {
      final v = geometry!.houseView(style, direction);
      final img = Image.asset(
        geometry.sprites[v.sprite]!.asset,
        height: height,
        fit: BoxFit.contain,
      );
      return v.mirror ? Transform.flip(flipX: true, child: img) : img;
    }

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              children: [
                Text(
                  l.claimTitle(widget.slot + 1),
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: SvColors.night,
                  ),
                ),
                if (widget.intro || widget.seat != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    key: const ValueKey('claim-intro'),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: SvColors.glow.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      widget.seat != null
                          ? l.seatWelcome(widget.seat!.name)
                          : l.firstHouseIntro,
                      style: const TextStyle(color: SvColors.night),
                    ),
                  ),
                ],
                if (geometry != null)
                  Center(child: houseImage(d.style, d.direction, 130)),
                TextField(
                  key: const ValueKey('nickname'),
                  controller: _nick,
                  autofocus: true,
                  onChanged: (v) => d.nickname = v,
                  decoration: InputDecoration(
                    labelText: '${l.nickname} *',
                    hintText: l.nicknameHint,
                    errorText: _nickError,
                    counterText: '${charLength(_nick.text)}/$nicknameMax',
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  l.houseStyle,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: SvColors.night,
                  ),
                ),
                const SizedBox(height: 8),
                if (geometry != null)
                  LayoutBuilder(
                    builder: (context, c) {
                      // Icon grows with the tile (tablets) and the tile is only as tall as its content.
                      final icon = ((c.maxWidth - 16) / 3 * 0.55).clamp(
                        54.0,
                        96.0,
                      );
                      return GridView(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          mainAxisExtent: icon + 38,
                        ),
                        children: [
                          for (final s in pickerStyles)
                            _PickTile(
                              key: ValueKey('style-${s.name}'),
                              selected: d.style == s,
                              label: widget.styleLabel(l, s),
                              onTap: () => setState(() => d.style = s),
                              child: houseImage(s, 0, icon),
                            ),
                        ],
                      );
                    },
                  ),
                const SizedBox(height: 14),
                Text(
                  l.doorDirection,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: SvColors.night,
                  ),
                ),
                const SizedBox(height: 8),
                if (geometry != null)
                  Row(
                    children: [
                      for (final dir in [0, 1, 2, 3]) ...[
                        if (dir > 0) const SizedBox(width: 8),
                        Expanded(
                          child: _PickTile(
                            key: ValueKey('direction-$dir'),
                            selected: d.direction == dir,
                            label: [
                              l.dirFrontLeft,
                              l.dirFrontRight,
                              l.dirBackRight,
                              l.dirBackLeft,
                            ][dir],
                            note: geometry.lots[widget.slot].facing == dir
                                ? l.dirTowardCentre
                                : null,
                            onTap: () => setState(() => d.direction = dir),
                            child: houseImage(d.style, dir, 44),
                          ),
                        ),
                      ],
                    ],
                  ),
                const SizedBox(height: 16),
                Text(
                  '${l.photo} ${l.optional}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: SvColors.night,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 72,
                        height: 72,
                        child: d.photo != null
                            ? Image.memory(d.photo!, fit: BoxFit.cover)
                            : Container(
                                color: SvColors.sky,
                                child: const Icon(
                                  Icons.photo_outlined,
                                  color: SvColors.sage,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          OutlinedButton(
                            key: const ValueKey('pick-photo'),
                            onPressed: _photoBusy ? null : _pickPhoto,
                            child: Text(
                              _photoBusy
                                  ? '…'
                                  : (d.photo != null
                                        ? l.changePhoto
                                        : l.choosePhoto),
                            ),
                          ),
                          if (d.photo != null)
                            TextButton(
                              onPressed: () => setState(() => d.photo = null),
                              child: Text(l.removePhoto),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  key: const ValueKey('message'),
                  controller: _msg,
                  maxLines: 2,
                  onChanged: (v) => setState(() => d.message = v),
                  decoration: InputDecoration(
                    labelText: '${l.message} ${l.optional}',
                    hintText: [
                      l.messagePrompt1,
                      l.messagePrompt2,
                      l.messagePrompt3,
                    ][widget.slot % 3],
                    errorText: _msgError,
                    counterText: '${charLength(_msg.text)}/$messageMax',
                  ),
                ),
                const SizedBox(height: 8),
                Text.rich(
                  TextSpan(
                    children: [
                      if (ref
                              .watch(villageProvider(widget.villageId))
                              .value
                              ?.isPrivate !=
                          true)
                        TextSpan(text: '${l.visibilityNote} '),
                      WidgetSpan(
                        child: GestureDetector(
                          onTap: () => launchUrl(
                            Uri.parse('$webBase/privacy/'),
                            mode: LaunchMode.externalApplication,
                          ),
                          child: Text(
                            l.privacyPolicy,
                            style: const TextStyle(
                              fontSize: 12,
                              decoration: TextDecoration.underline,
                              color: SvColors.night,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: SvColors.night.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          // Sticky footer: errors stay on screen next to the button (no scrolling needed).
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_submitError != null) ...[
                  ErrorBox(
                    _submitError!,
                    action: _moveTo == null
                        ? null
                        : OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 44),
                            ),
                            onPressed: () => Navigator.pop(context, _moveTo),
                            child: Text(l.moveToSlot(_moveTo! + 1)),
                          ),
                  ),
                  const SizedBox(height: 10),
                ],
                FilledButton(
                  key: const ValueKey('submit-house'),
                  onPressed: _busy || _photoBusy ? null : _submit,
                  child: Text(_busy ? l.submitting : l.submitHouse),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Selectable tile (house type / door direction) with a picture and a label.
class _PickTile extends StatelessWidget {
  const _PickTile({
    super.key,
    required this.selected,
    required this.label,
    required this.onTap,
    required this.child,
    this.note,
  });
  final bool selected;
  final String label;
  final String? note;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    child: Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? SvColors.night : Colors.transparent,
          width: 2,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              child,
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: SvColors.night,
                ),
              ),
              if (note != null)
                Text(
                  note!,
                  style: const TextStyle(fontSize: 10, color: SvColors.sage),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------- photo frame sheet

/// The house sheet closes with this when the viewer knocks (the knock plays on the map).
const _knockResult = 'knock';

class _FrameSheet extends ConsumerStatefulWidget {
  const _FrameSheet({
    required this.villageId,
    required this.house,
    required this.isMine,
    required this.isOwner,
    required this.myHouseId,
    required this.styleLabel,
  });
  final String villageId;
  final House house;
  final bool isMine;
  final bool isOwner;

  /// The viewer's own house in this village (null: not moved in, so no gifts to give).
  final String? myHouseId;
  final String Function(AppLocalizations, HouseStyle) styleLabel;

  @override
  ConsumerState<_FrameSheet> createState() => _FrameSheetState();
}

class _FrameSheetState extends ConsumerState<_FrameSheet> {
  Future<String>? _url;
  late bool _hasPhoto = widget.house.hasPhoto;
  bool _confirm = false;
  bool _busy = false;
  String? _notice;
  String? _error;
  String? _giftNote;
  bool _gifting = false;

  VillageNotifier get _n =>
      ref.read(villageProvider(widget.villageId).notifier);

  @override
  void initState() {
    super.initState();
    if (_hasPhoto) _url = _n.photoUrl(widget.house.id);
  }

  Future<void> _changePhoto() async {
    final l = AppLocalizations.of(context);
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 2048,
      maxHeight: 2048,
    );
    if (file == null) return;
    setState(() => _busy = true);
    try {
      final jpeg = await preparePhoto(await file.readAsBytes());
      final r = await _n.uploadPhoto(widget.house.id, jpeg);
      if (!mounted) return;
      setState(() {
        if (r.ok) {
          _hasPhoto = true;
          _url = _n.photoUrl(widget.house.id);
          _error = null;
        } else {
          _error = trKey(l, r.error!);
        }
      });
    } on PhotoException catch (e) {
      if (mounted) {
        setState(
          () => _error = trKey(
            l,
            e.code == 'tooLarge' ? 'errPhotoTooLarge' : 'errPhotoUnsupported',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _giftName(AppLocalizations l, String kind) => switch (kind) {
    'snowman' => l.giftSnowman,
    'cocoa' => l.giftCocoa,
    'star' => l.giftStar,
    _ => l.giftGift,
  };

  /// Received gifts (blocked givers hidden) and, for a neighbor who has moved in, four stickers to give.
  List<Widget> _gifts(AppLocalizations l) {
    final blockedIds = ref.watch(identityProvider).blocked;
    final house =
        ref
            .watch(villageProvider(widget.villageId))
            .value
            ?.houses
            .where((x) => x.id == widget.house.id)
            .firstOrNull ??
        widget.house;
    final gifts = house.gifts
        .where((g) => !blockedIds.contains(g.fromHouse))
        .toList();
    final mine = gifts
        .where((g) => g.fromHouse == widget.myHouseId)
        .firstOrNull
        ?.kind;
    final canGive = widget.myHouseId != null && !widget.isMine;
    final small = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: SvColors.night.withValues(alpha: 0.6),
    );
    return [
      if (gifts.isNotEmpty) ...[
        const SizedBox(height: 14),
        Text(l.giftsTitle, textAlign: TextAlign.center, style: small),
        const SizedBox(height: 6),
        Wrap(
          key: const ValueKey('house-gifts'),
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final g in gifts)
              Semantics(
                label: '${g.from} · ${_giftName(l, g.kind)}',
                excludeSemantics: true,
                child: Chip(
                  label: Text('${giftEmoji[g.kind]} ${g.from}'),
                  visualDensity: VisualDensity.compact,
                ),
              ),
          ],
        ),
      ],
      if (canGive) ...[
        const SizedBox(height: 14),
        Text(l.giveGift, textAlign: TextAlign.center, style: small),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final k in giftKinds)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: OutlinedButton(
                    key: ValueKey('gift-$k'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 58),
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      side: BorderSide(
                        color: mine == k
                            ? SvColors.night
                            : SvColors.night.withValues(alpha: 0.15),
                        width: mine == k ? 2 : 1,
                      ),
                    ),
                    onPressed: _gifting
                        ? null
                        : () async {
                            setState(() => _gifting = true);
                            final r = await _n.sendGift(widget.house.id, k);
                            if (!mounted) return;
                            setState(() {
                              _gifting = false;
                              _giftNote = r.ok
                                  ? l.giftSent(widget.house.nickname)
                                  : trKey(l, r.error!);
                            });
                          },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          giftEmoji[k]!,
                          style: const TextStyle(fontSize: 22),
                        ),
                        Text(
                          _giftName(l, k),
                          style: const TextStyle(fontSize: 11),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (_giftNote != null) ...[
          const SizedBox(height: 6),
          Text(
            _giftNote!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: SvColors.night,
            ),
          ),
        ],
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final h = widget.house;
    final blocked =
        !widget.isMine && ref.watch(identityProvider).blocked.contains(h.id);
    if (blocked) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.blockedHouse,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: SvColors.night,
              ),
            ),
            const SizedBox(height: 24),
            const Center(child: Text('⛄', style: TextStyle(fontSize: 72))),
            const SizedBox(height: 24),
            OutlinedButton(
              key: const ValueKey('unblock'),
              onPressed: () =>
                  ref.read(identityProvider.notifier).setBlocked(h.id, false),
              child: Text(l.unblock),
            ),
          ],
        ),
      );
    }
    final date = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(h.createdAt.toLocal());
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.frameTitle(h.nickname),
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: SvColors.night,
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: Container(
              width: 300,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: SvColors.wood,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8EA),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: !_hasPhoto
                        ? Container(
                            color: SvColors.sky,
                            child: const Center(
                              child: Text('⛄', style: TextStyle(fontSize: 96)),
                            ),
                          )
                        : FutureBuilder<String>(
                            future: _url,
                            builder: (c, s) => s.hasError
                                ? Center(
                                    child: TextButton(
                                      onPressed: () => setState(
                                        () => _url = _n.photoUrl(h.id),
                                      ),
                                      child: Text(l.photoLoadFailed),
                                    ),
                                  )
                                : !s.hasData
                                ? const Center(
                                    child: CircularProgressIndicator(),
                                  )
                                : Image.network(
                                    s.data!,
                                    key: const ValueKey('frame-photo'),
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) =>
                                        Center(child: Text(l.photoLoadFailed)),
                                  ),
                          ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            h.message.isEmpty ? l.noMessage : '“${h.message}”',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              height: 1.5,
              color: SvColors.night,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${widget.styleLabel(l, h.style)} · ${l.joinedOn(date)}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: SvColors.night.withValues(alpha: 0.6),
            ),
          ),
          ..._gifts(l),
          if (!widget.isMine) ...[
            const SizedBox(height: 14),
            OutlinedButton(
              key: const ValueKey('knock'),
              onPressed: () => Navigator.pop(context, _knockResult),
              child: Text(l.knockButton),
            ),
          ],
          const Divider(height: 32),
          if (widget.isMine)
            OutlinedButton(
              onPressed: _busy ? null : _changePhoto,
              child: Text(_hasPhoto ? l.changePhoto : l.addPhoto),
            ),
          if (_error != null) ...[const SizedBox(height: 8), ErrorBox(_error!)],
          if (_notice != null) ...[
            const SizedBox(height: 8),
            Text(_notice!, textAlign: TextAlign.center),
          ],
          if (!widget.isMine && _notice == null)
            TextButton(
              onPressed: _busy
                  ? null
                  : () async {
                      setState(() => _busy = true);
                      final r = await _n.report(h.id);
                      if (!mounted) return;
                      setState(() {
                        _busy = false;
                        _notice = r.ok ? l.reported : trKey(l, r.error!);
                      });
                    },
              child: Text(l.report),
            ),
          if (!widget.isMine)
            TextButton(
              key: const ValueKey('block'),
              onPressed: () {
                ref.read(identityProvider.notifier).setBlocked(h.id, true);
                setState(() => _notice = null);
              },
              child: Text(l.block),
            ),
          if (widget.isMine || widget.isOwner)
            _confirm
                ? ErrorBox(
                    l.removeConfirm,
                    action: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => setState(() => _confirm = false),
                            child: Text(l.cancel),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: SvColors.danger,
                            ),
                            onPressed: _busy
                                ? null
                                : () async {
                                    setState(() => _busy = true);
                                    final r = await _n.removeHouse(h.id);
                                    if (!mounted) return;
                                    if (r.ok) {
                                      Navigator.pop(this.context, true);
                                    } else {
                                      setState(() {
                                        _busy = false;
                                        _error = trKey(l, r.error!);
                                      });
                                    }
                                  },
                            child: Text(l.removeButton),
                          ),
                        ),
                      ],
                    ),
                  )
                : TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: SvColors.danger,
                    ),
                    onPressed: () => setState(() => _confirm = true),
                    child: Text(widget.isMine ? l.removeMine : l.removeAsOwner),
                  ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- expansion sheet

/// "마을 넓히기": pick a district; each paid step opens its next half (3 lots).
/// Free 6 → 9 ₩2,900 → 12 ₩6,900 → 15 ₩12,900 → then ₩25,900 per step, up to 60.
class _UpgradeSheet extends ConsumerStatefulWidget {
  const _UpgradeSheet({
    required this.village,
    required this.geometry,
    this.district,
  });
  final Village village;
  final geo.VillageGeometry geometry;
  final int? district;
  @override
  ConsumerState<_UpgradeSheet> createState() => _UpgradeSheetState();
}

class _UpgradeSheetState extends ConsumerState<_UpgradeSheet> {
  Package? _package;

  /// Store prices of every tier (local currency) for the price ladder; empty until loaded.
  Map<int, int> _credits = const {};
  bool _loading = true;
  bool _busy = false;
  String? _status;
  String? _error;
  late int? _selected =
      widget.district != null &&
          districtState(widget.village.openHalves, widget.district!) < 2
      ? widget.district
      : _choices
                .where((d) => districtState(widget.village.openHalves, d) == 1)
                .firstOrNull ??
            _choices.firstOrNull;

  VillageNotifier get _n =>
      ref.read(villageProvider(widget.village.id).notifier);
  String get _installId => ref.read(identityProvider).installId;
  int get _tier => stepTier(widget.village.capacity);
  List<int> get _choices => [
    for (var d = 0; d < districtCount; d++)
      if (districtState(widget.village.openHalves, d) < 2) d,
  ];

  /// Re-reads the wallet when a pending payment completes or the app returns to the foreground.
  StreamSubscription<void>? _changes;

  /// While a pass is awaited the wallet is re-read on a timer: the webhook credits it some time
  /// after the store reports the payment, with no event to the app.
  Timer? _poll;

  bool get _awaitingPass =>
      _tier > 0 &&
      (_credits[_tier] ?? 0) == 0 &&
      ref.read(purchaseServiceProvider).isPending(_installId, _tier);

  /// A purchase of this tier ended without success in the last ten minutes: the wallet is still
  /// re-read (the payment may have been requested all the same) but nothing is blocked.
  bool get _checkingPass =>
      _tier > 0 &&
      (_credits[_tier] ?? 0) == 0 &&
      ref.read(purchaseServiceProvider).isChecking(_installId, _tier);

  @override
  void initState() {
    super.initState();
    _changes = ref.read(purchaseServiceProvider).changes.listen((_) {
      if (!_busy) _load();
    });
    _poll = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_busy && !_loading && (_awaitingPass || _checkingPass)) _load();
    });
    _load();
  }

  @override
  void dispose() {
    _poll?.cancel();
    _changes?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final purchases = ref.read(purchaseServiceProvider);
    final results = await Future.wait<Object?>([
      _n.walletCredits().catchError((_) => <int, int>{}),
      purchases.available && _tier > 0
          ? purchases.tierPackage(_installId, _tier)
          : Future<Package?>.value(null),
    ]);
    if (!mounted) return;
    final credits = results[0] as Map<int, int>;
    purchases.noteWallet(_installId, credits);
    setState(() {
      _credits = credits;
      _package = results[1] as Package?;
      _loading = false;
    });
  }

  /// [paidAt]: the store just took this payment (when its sheet was opened).
  Future<void> _apply(
    Future<ActionOutcome> Function() action, {
    DateTime? paidAt,
  }) async {
    final l = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
      _status = l.upgradeWaiting;
    });
    final r = await action();
    if (!mounted) return;
    if (r.ok) {
      Navigator.pop(context, _selected);
      return;
    }
    if (paidAt != null && r.error == VillageNotifier.passNotInWallet) {
      // Paid, but the pass hasn't reached the wallet yet: same as an awaited payment, so the buy
      // button stays blocked (no second purchase) until the pass arrives.
      ref.read(purchaseServiceProvider).markPending(_installId, _tier, paidAt);
      setState(() {
        _busy = false;
        _status = null;
      });
      return;
    }
    setState(() {
      _busy = false;
      _status = null;
      _error = trKey(l, r.error!);
    });
  }

  Future<void> _buy() async {
    final l = AppLocalizations.of(context);
    final package = _package;
    final district = _selected;
    if (package == null || district == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final startedAt = DateTime.now();
    final outcome = await ref
        .read(purchaseServiceProvider)
        .buy(_installId, package);
    if (!mounted) return;
    switch (outcome) {
      case PurchaseOutcome.purchased:
        await _apply(
          () => _n.applyUpgradeAfterPurchase(_tier, district),
          paidAt: startedAt,
        );
      case PurchaseOutcome.pending:
        // Not a failure: the store credits the pass once the payment is approved.
        ref
            .read(purchaseServiceProvider)
            .markPending(_installId, _tier, startedAt);
        setState(() => _busy = false);
      case PurchaseOutcome.cancelled:
        // Says nothing, but an Ask to Buy request can come back as a cancel: keep checking.
        ref
            .read(purchaseServiceProvider)
            .markChecking(_installId, _tier, startedAt);
        setState(() => _busy = false);
      case PurchaseOutcome.failed:
        // Not declared a failure: the payment may still be approved.
        ref
            .read(purchaseServiceProvider)
            .markChecking(_installId, _tier, startedAt);
        setState(() {
          _busy = false;
          _status = l.purchaseWillArrive;
        });
      case PurchaseOutcome.unavailable:
        // The store was never reached.
        setState(() {
          _busy = false;
          _error = l.errPurchaseFailed;
        });
    }
  }

  Widget _districtName(String name) {
    // Two lines at most: on a 320 px wide screen a third line overflowed the fixed-height card.
    final text = Text(
      name,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontWeight: FontWeight.w700,
        color: SvColors.night,
      ),
    );
    return name.contains(' ')
        ? text
        : FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: text,
          );
  }

  Widget _landmark(geo.VillageGeometry g, geo.DistrictDef d) {
    final f = d.facility;
    if (f == null) {
      return const Center(
        child: SizedBox(
          width: 44,
          height: 22,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: Color(0xFFA9CFE6),
              shape: StadiumBorder(
                side: BorderSide(color: Color(0xFF7FA9C4), width: 2),
              ),
            ),
          ),
        ),
      );
    }
    return Image.asset(g.sprites[f.sprite]!.asset, fit: BoxFit.contain);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final purchases = ref.watch(purchaseServiceProvider);
    final lang = Localizations.localeOf(context).languageCode;
    final g = widget.geometry;
    final v = widget.village;
    Widget action;
    if (_tier == 0) {
      action = FilledButton(
        onPressed: null,
        child: Text(l.maxVillage(maxCapacity)),
      );
    } else if (_loading) {
      action = const Center(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: CircularProgressIndicator(),
        ),
      );
    } else if ((_credits[_tier] ?? 0) > 0) {
      action = FilledButton(
        key: const ValueKey('use-credit'),
        onPressed: _busy || _selected == null
            ? null
            : () => _apply(() => _n.applyUpgrade(_selected!)),
        child: Text(l.useCredit),
      );
    } else if (_package != null) {
      final pending = purchases.isPending(_installId, _tier);
      action = FilledButton(
        key: const ValueKey('buy-upgrade'),
        onPressed: _busy || pending || _selected == null ? null : _buy,
        child: Text(l.buyDistrict(_package!.storeProduct.priceString)),
      );
    } else {
      action = FilledButton(
        onPressed: null,
        child: Text(l.purchasesUnavailable),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.growBig,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: SvColors.night,
            ),
          ),
          if (_tier > 0) ...[
            const SizedBox(height: 12),
            Text(
              l.pickDistrict,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: SvColors.night,
              ),
            ),
            const SizedBox(height: 8),
            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              // Fixed height, so the cards don't stretch on a tablet.
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                mainAxisExtent: 76,
              ),
              children: [
                for (final d in _choices)
                  Semantics(
                    button: true,
                    selected: _selected == d,
                    label: g.districts[d].name(lang),
                    child: Material(
                      key: ValueKey('district-pick-$d'),
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: _selected == d
                              ? SvColors.night
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: _busy
                            ? null
                            : () => setState(() => _selected = d),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          child: Row(
                            children: [
                              // The district's landmark (its name comes from it); the lake has a pond.
                              SizedBox(
                                width: 52,
                                height: 52,
                                child: _landmark(g, g.districts[d]),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // A name without spaces (German compounds, Japanese) shrinks to one
                                    // line instead of breaking mid-word.
                                    _districtName(g.districts[d].name(lang)),
                                    if (districtState(v.openHalves, d) == 1)
                                      Text(
                                        l.districtHalf,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: SvColors.night.withValues(
                                            alpha: 0.65,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          if (_status != null) ...[
            Text(_status!, textAlign: TextAlign.center),
            const SizedBox(height: 8),
          ] else if (_awaitingPass) ...[
            Text(
              l.purchasePendingApproval,
              key: const ValueKey('purchase-pending'),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
          ],
          if (_error != null) ...[ErrorBox(_error!), const SizedBox(height: 8)],
          action,
          if (purchases.available)
            TextButton(
              onPressed: _busy
                  ? null
                  : () async {
                      final ok = await purchases.restore(_installId);
                      if (!context.mounted) return;
                      showToast(context, ok ? l.restored : l.errPurchaseFailed);
                      _load();
                    },
              child: Text(l.restorePurchases),
            ),
        ],
      ),
    );
  }
}

/// Owner of a private village: join requests (approve / decline) and members (remove).
class _MembersSheet extends ConsumerStatefulWidget {
  const _MembersSheet({required this.villageId});
  final String villageId;

  @override
  ConsumerState<_MembersSheet> createState() => _MembersSheetState();
}

class _MembersSheetState extends ConsumerState<_MembersSheet> {
  String? _busyUser;

  Future<void> _decide(String userId, {required bool approve}) async {
    setState(() => _busyUser = userId);
    final r = await ref
        .read(villageProvider(widget.villageId).notifier)
        .decideMember(userId, approve: approve);
    if (!mounted) return;
    setState(() => _busyUser = null);
    if (!r.ok) {
      showToast(context, trKey(AppLocalizations.of(context), r.error!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(membersProvider(widget.villageId));
    final list = async.value ?? const [];
    final pending = list.where((m) => !m.approved).toList();
    final approved = list.where((m) => m.approved).toList();
    const heading = TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w800,
      color: SvColors.night,
    );
    const small = Size(64, 40);

    Widget row(String userId, String nickname, List<Widget> actions) => Padding(
      key: ValueKey('member-$userId'),
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              nickname,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: SvColors.night,
              ),
            ),
          ),
          if (_busyUser == userId)
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            ...actions,
        ],
      ),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (async.isLoading && !async.hasValue)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (async.hasError && !async.hasValue)
            ErrorBox(l.errNetwork)
          else ...[
            if (pending.isNotEmpty) ...[
              Text(l.requestJoin, style: heading),
              const SizedBox(height: 6),
              for (final m in pending)
                row(m.userId, m.nickname, [
                  TextButton(
                    key: ValueKey('decline-${m.userId}'),
                    style: TextButton.styleFrom(minimumSize: small),
                    onPressed: () => _decide(m.userId, approve: false),
                    child: Text(l.decline),
                  ),
                  const SizedBox(width: 6),
                  FilledButton(
                    key: ValueKey('approve-${m.userId}'),
                    style: FilledButton.styleFrom(minimumSize: small),
                    onPressed: () => _decide(m.userId, approve: true),
                    child: Text(l.approve),
                  ),
                ]),
              const SizedBox(height: 16),
            ],
            Text(l.members, style: heading),
            const SizedBox(height: 6),
            if (approved.isEmpty)
              Text(
                l.noMembers,
                style: TextStyle(color: SvColors.night.withValues(alpha: 0.7)),
              ),
            for (final m in approved)
              row(m.userId, m.nickname, [
                TextButton(
                  key: ValueKey('remove-${m.userId}'),
                  style: TextButton.styleFrom(
                    minimumSize: small,
                    foregroundColor: SvColors.danger,
                  ),
                  onPressed: () => _decide(m.userId, approve: false),
                  child: Text(l.removeMember),
                ),
              ]),
          ],
        ],
      ),
    );
  }
}

/// Owner: keep an empty lot for a named friend and copy that friend's own link (message + link).
class _KeepSeats extends ConsumerStatefulWidget {
  const _KeepSeats({required this.villageId});
  final String villageId;

  @override
  ConsumerState<_KeepSeats> createState() => _KeepSeatsState();
}

class _KeepSeatsState extends ConsumerState<_KeepSeats> {
  final _name = TextEditingController();
  bool _busy = false;
  String? _status;

  VillageNotifier get _notifier =>
      ref.read(villageProvider(widget.villageId).notifier);

  Future<bool> _hand(int slot, String who) async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    final r = await _notifier.setSeat(slot, who);
    if (!mounted) return false;
    setState(() => _busy = false);
    if (!r.ok) {
      setState(() => _status = trKey(l, r.error!));
      return false;
    }
    final link = seatUrl(widget.villageId, r.value as String);
    await Clipboard.setData(
      ClipboardData(text: '${l.seatShareText(who)}\n$link'),
    );
    if (mounted) setState(() => _status = l.seatCopied(who));
    return true;
  }

  Future<void> _keep(Village v) async {
    final l = AppLocalizations.of(context);
    final who = _name.text.trim();
    if (who.isEmpty) return;
    final free = v.claimableSlots();
    if (free.isEmpty) {
      setState(() => _status = l.seatNoFree);
      return;
    }
    if (await _hand(free.first, who)) _name.clear();
  }

  Future<void> _release(int slot) async {
    setState(() => _busy = true);
    final r = await _notifier.clearSeat(slot);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _status = r.ok ? null : trKey(AppLocalizations.of(context), r.error!);
    });
  }

  int? _waited(Seat st) =>
      st.since == null ? null : daysSince(st.since!, DateTime.now());

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final v = ref.watch(villageProvider(widget.villageId)).value;
    if (v == null) return const SizedBox.shrink();
    return Container(
      key: const ValueKey('keep-seats'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '🔖 ${l.seatTitle}',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: SvColors.night,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l.seatLead,
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              color: SvColors.night.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const ValueKey('seat-name'),
                  controller: _name,
                  maxLength: 10,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _busy ? null : _keep(v),
                  decoration: InputDecoration(
                    labelText: l.seatName,
                    hintText: l.seatNamePlaceholder,
                    counterText: '',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                key: const ValueKey('seat-reserve'),
                style: FilledButton.styleFrom(
                  backgroundColor: SvColors.glow,
                  foregroundColor: SvColors.night,
                  minimumSize: const Size(64, 44),
                ),
                onPressed: _busy ? null : () => _keep(v),
                child: Text(l.seatReserve),
              ),
            ],
          ),
          for (final st in v.seats)
            Container(
              key: ValueKey('seat-${st.slot}'),
              margin: const EdgeInsets.only(top: 6),
              padding: const EdgeInsets.only(left: 12),
              decoration: BoxDecoration(
                color: SvColors.sky,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.seatChip(st.name),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: SvColors.night,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _busy ? null : () => _hand(st.slot, st.name),
                        child: Text(
                          (_waited(st) ?? 0) > 0
                              ? l.seatResend
                              : l.seatCopyLink,
                        ),
                      ),
                      TextButton(
                        onPressed: _busy ? null : () => _release(st.slot),
                        child: Text(l.seatRelease),
                      ),
                    ],
                  ),
                  // How long the friend has not come ("오늘 맡아 뒀어요" / "아직 안 왔어요 · 기다린 지 3일"),
                  // on its own line so it is never cut short by the buttons.
                  if (_waited(st) case final d?)
                    Padding(
                      padding: const EdgeInsets.only(right: 12, bottom: 8),
                      child: Text(
                        d == 0 ? l.seatWaitingToday : l.seatWaiting(d),
                        key: ValueKey('seat-waiting-${st.slot}'),
                        style: TextStyle(
                          fontSize: 12,
                          color: SvColors.night.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          if (_status != null) ...[
            const SizedBox(height: 6),
            Text(
              _status!,
              key: const ValueKey('seat-status'),
              style: const TextStyle(fontSize: 12, color: SvColors.night),
            ),
          ],
        ],
      ),
    );
  }
}

/// "하늘님, 바다님이 새로 입주했어요" / "내 집 앞에 새 선물 2개" (blocked neighbors are counted, not named).
List<String> newsParts(
  AppLocalizations l,
  VillageNews news,
  Iterable<String> blocked,
) {
  final names = [
    for (final h in news.houses)
      if (!blocked.contains(h.id)) h.nickname,
  ];
  final total = news.houses.length;
  return [
    if (total > 0)
      if (names.isEmpty)
        l.newNeighbors(total)
      else if (total == 1)
        l.newsJoinedOne(names[0])
      else if (total == 2 && names.length == 2)
        l.newsJoinedTwo(names[0], names[1])
      else
        l.newsJoinedMany(names[0], total - 1),
    if (news.gifts > 0) l.newsGifts(news.gifts),
  ];
}

class _NewsBanner extends StatelessWidget {
  const _NewsBanner({required this.parts, required this.onClose});
  final List<String> parts;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        key: const ValueKey('village-news'),
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 2, right: 8),
              child: Text('✨', style: TextStyle(fontSize: 14)),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.newsSince,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: SvColors.night,
                    ),
                  ),
                  for (final p in parts)
                    Text(
                      p,
                      style: const TextStyle(
                        fontSize: 13,
                        color: SvColors.night,
                      ),
                    ),
                ],
              ),
            ),
            IconButton(
              key: const ValueKey('village-news-close'),
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              visualDensity: VisualDensity.compact,
              onPressed: onClose,
              icon: const Icon(Icons.close, size: 18, color: SvColors.night),
            ),
          ],
        ),
      ),
    );
  }
}

/// Draft of the owner's look while editing.
class _LookDraft {
  const _LookDraft({
    required this.pathStyle,
    required this.decor,
    required this.items,
    this.selected,
  });
  final PathStyle pathStyle;
  final Map<String, Offset> decor;
  final List<VillageItem> items;

  /// Selected item (index in [items]).
  final int? selected;

  static const _keep = Object();

  _LookDraft copyWith({
    PathStyle? pathStyle,
    Map<String, Offset>? decor,
    List<VillageItem>? items,
    Object? selected = _keep,
  }) => _LookDraft(
    pathStyle: pathStyle ?? this.pathStyle,
    decor: decor ?? this.decor,
    items: items ?? this.items,
    selected: identical(selected, _keep) ? this.selected : selected as int?,
  );
}

/// Item kind → its name in the current language.
String itemName(AppLocalizations l, String kind) => switch (kind) {
  'lamp' => l.itemLamp,
  'bench' => l.itemBench,
  'sled' => l.itemSled,
  'snowman_lantern' => l.itemSnowmanLantern,
  'bush' => l.itemBush,
  'signpost' => l.itemSignpost,
  'fir' => l.itemFir,
  'pines' => l.itemPines,
  'rock' => l.itemRock,
  _ => kind,
};

/// Horizontally scrolling item palette: sprite thumbnail + name; a tap adds one.
class _ItemPalette extends StatelessWidget {
  const _ItemPalette({
    required this.geometry,
    required this.enabled,
    required this.onAdd,
  });
  final geo.VillageGeometry geometry;
  final bool enabled;
  final ValueChanged<String> onAdd;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final kinds = [
      for (final MapEntry(:key, :value) in itemSprites.entries)
        if (geometry.sprites.containsKey(value)) key,
    ];
    return SizedBox(
      key: const ValueKey('item-palette'),
      height: 84,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: kinds.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (context, k) {
          final kind = kinds[k];
          final name = itemName(l, kind);
          return Semantics(
            button: true,
            enabled: enabled,
            label: name,
            excludeSemantics: true,
            child: Opacity(
              opacity: enabled ? 1 : 0.45,
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  key: ValueKey('item-add-$kind'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: enabled ? () => onAdd(kind) : null,
                  child: SizedBox(
                    width: 72,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          geometry.sprites[itemSprites[kind]]!.asset,
                          width: 48,
                          height: 48,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.medium,
                        ),
                        const SizedBox(height: 2),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: SvColors.night,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The guide step for this village, or null: build my house first, then invite, then open a house.
/// A step that cannot be done here (no free lot, no house yet) is passed over, not marked done.
@visibleForTesting
CoachStep? coachStepFor(
  Village v, {
  required bool hasHouse,
  required bool canClaim,
  required Set<CoachStep> done,
}) {
  if (v.locked) return null;
  final claimPending = !hasHouse && canClaim && !done.contains(CoachStep.claim);
  if (claimPending) return CoachStep.claim;
  if (hasHouse && !done.contains(CoachStep.invite)) return CoachStep.invite;
  if (v.houses.isNotEmpty && !done.contains(CoachStep.frame)) {
    return CoachStep.frame;
  }
  return null;
}

/// The house the frame step rings: a neighbor's if there is one (their photo is the point), else my own.
@visibleForTesting
int? coachHouseSlot(Village v, String? myHouseId, Set<String> blocked) {
  final shown = [
    for (final h in v.houses)
      if (!blocked.contains(h.id)) h,
  ];
  final other = shown.where((h) => h.id != myHouseId).firstOrNull;
  return (other ?? shown.firstOrNull)?.slot;
}
