import 'package:flutter/material.dart';

import '../data/models.dart';
import '../l10n/app_localizations.dart';
import '../scene/village_events.dart';
import '../ui/common.dart';

/// What the snowman sheet's button offers this viewer.
enum SnowmanAction {
  /// Has a house here and has not rolled today.
  roll,

  /// Their house already rolled today.
  rolled,

  /// No house in this village.
  needHouse,
}

SnowmanAction snowmanAction(Snowman s, String? myHouseId) => myHouseId == null
    ? SnowmanAction.needHouse
    : s.rolledToday(myHouseId)
    ? SnowmanAction.rolled
    : SnowmanAction.roll;

/// The village snowman: its stage, how many rolls so far, who rolled today and the roll button.
/// [myHouseId] = the viewer's house in this village (null = none). [onRoll] returns whether it worked.
class SnowmanSheet extends StatefulWidget {
  const SnowmanSheet({
    super.key,
    required this.snowman,
    required this.myHouseId,
    required this.onRoll,
    this.blocked = const {},
  });
  final Snowman snowman;
  final String? myHouseId;
  final Set<String> blocked;
  final Future<bool> Function() onRoll;

  @override
  State<SnowmanSheet> createState() => _SnowmanSheetState();
}

class _SnowmanSheetState extends State<SnowmanSheet> {
  bool _busy = false;
  bool _failed = false;
  int _bump = 0;

  Future<void> _roll() async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    final ok = await widget.onRoll();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _failed = !ok;
      if (ok) _bump++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = widget.snowman;
    final action = snowmanAction(s, widget.myHouseId);
    final names = [
      for (final t in s.today)
        if (!widget.blocked.contains(t.house)) t.name,
    ];
    final small = TextStyle(
      fontSize: 14,
      height: 1.45,
      color: SvColors.night.withValues(alpha: 0.75),
    );
    return SingleChildScrollView(
      key: const ValueKey('snowman-sheet'),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.snowmanTitle,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: SvColors.night,
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF39336E), Color(0xFF7474AA)],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: SnowmanFigure(
                    key: const ValueKey('snowman-preview'),
                    stage: s.stage,
                    bump: _bump,
                    // Ground point of the snowman sprites (village-geometry.json snowman_s5 anchor).
                    pivot: const Alignment(-0.05, 0.85),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(l.snowmanLead, textAlign: TextAlign.center, style: small),
          const SizedBox(height: 12),
          Text(
            s.stage >= snowmanStageMax
                ? l.snowmanDone(s.rolls)
                : l.snowmanProgress(s.rolls, s.left),
            key: const ValueKey('snowman-progress'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: SvColors.night,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            names.isEmpty
                ? l.snowmanNobodyToday
                : l.snowmanToday(names.join(', ')),
            key: const ValueKey('snowman-today'),
            textAlign: TextAlign.center,
            style: small,
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const ValueKey('snowman-roll'),
            onPressed: action == SnowmanAction.roll && !_busy ? _roll : null,
            child: Text(switch (action) {
              SnowmanAction.roll => l.snowmanRoll,
              SnowmanAction.rolled => l.snowmanRolled,
              SnowmanAction.needHouse => l.snowmanNeedHouse,
            }, textAlign: TextAlign.center),
          ),
          if (_failed) ...[
            const SizedBox(height: 8),
            ErrorBox(l.snowmanFailed, key: const ValueKey('snowman-error')),
          ],
        ],
      ),
    );
  }
}
