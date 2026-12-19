import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import 'amount_text.dart';

/// Membre affiché sur le cadran, dans l'ordre de passage.
class DialMember {
  final String name;
  final bool isMe;
  const DialMember({required this.name, this.isMe = false});
}

/// État d'une place sur le cadran.
enum DialSlot { done, current, upcoming }

/// Cadran du daret : anneau des membres dans l'ordre de passage, arc de progression
/// et disque central avec le tour en cours et le bénéficiaire.
class DaretDial extends StatefulWidget {
  /// Membres dans l'ordre de passage (position 1 en haut, sens horaire).
  final List<DialMember> members;

  /// Numéro du tour en cours (à partir de 1). `null` : pas encore commencé.
  /// Au-delà du nombre de membres : tous les tours sont versés.
  final int? currentRound;

  /// Prénom du bénéficiaire du tour en cours.
  final String? beneficiaryName;

  /// Cagnotte du tour.
  final double? amount;

  const DaretDial({
    super.key,
    required this.members,
    required this.currentRound,
    this.beneficiaryName,
    this.amount,
  });

  static const double size = 300;
  static const double ringRadius = 118;
  static const double discRadius = 78;
  static const double avatarSize = 40;
  static const double currentAvatarSize = 48;

  @override
  State<DaretDial> createState() => _DaretDialState();
}

class _DaretDialState extends State<DaretDial> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
  late final Animation<double> _t = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Animation d'entrée au premier affichage, sauf si l'utilisateur réduit les animations.
    if (MediaQuery.disableAnimationsOf(context)) {
      _ctrl.value = 1;
    } else {
      _ctrl.forward();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  DialSlot _slot(int position) {
    final current = widget.currentRound;
    if (current == null) return DialSlot.upcoming;
    if (position < current) return DialSlot.done;
    if (position == current) return DialSlot.current;
    return DialSlot.upcoming;
  }

  String _semantics() {
    final n = widget.members.length;
    final current = widget.currentRound;
    final parts = <String>[
      if (current == null) 'Pas encore commencé, $n membres',
      if (current != null && current > n) 'Tous les tours sont versés',
      if (current != null && current <= n) 'Tour $current sur $n',
      if (widget.beneficiaryName != null && current != null && current <= n)
        '${widget.beneficiaryName} reçoit${widget.amount != null ? ' ${formatMad(widget.amount!)}' : ''}',
    ];
    final me = widget.members.indexWhere((m) => m.isMe);
    if (me >= 0) parts.add('Votre position : ${me + 1}');
    return parts.join('. ');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final n = widget.members.length;
    final current = widget.currentRound;
    final done = current == null ? 0 : (current - 1).clamp(0, n);
    final progress = n == 0 ? 0.0 : done / n;
    const center = DaretDial.size / 2;

    return Semantics(
      label: _semantics(),
      container: true,
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox.square(
          dimension: DaretDial.size,
          child: AnimatedBuilder(
            animation: _t,
            builder: (context, _) {
              final t = _t.value;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _DialPainter(
                        progress: progress * t,
                        track: c.track,
                        arc: c.progress,
                        disc: c.surface,
                      ),
                    ),
                  ),
                  for (var i = 0; i < n; i++)
                    _positioned(
                      index: i,
                      count: n,
                      center: center,
                      t: t,
                      child: DaretDialAvatar(
                        label: widget.members[i].isMe ? 'Vous' : initialsOf(widget.members[i].name),
                        slot: _slot(i + 1),
                        isMe: widget.members[i].isMe,
                      ),
                    ),
                  Positioned.fill(child: Center(child: _CenterLabel(dial: widget, t: t))),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _positioned({
    required int index,
    required int count,
    required double center,
    required double t,
    required DaretDialAvatar child,
  }) {
    final angle = -math.pi / 2 + 2 * math.pi * index / count;
    final s = child.slot == DialSlot.current ? DaretDial.currentAvatarSize : DaretDial.avatarSize;
    // Apparition décalée dans l'ordre de passage.
    final start = count <= 1 ? 0.0 : 0.5 * index / (count - 1);
    final local = ((t - start) / 0.5).clamp(0.0, 1.0);
    return Positioned(
      left: center + DaretDial.ringRadius * math.cos(angle) - s / 2,
      top: center + DaretDial.ringRadius * math.sin(angle) - s / 2,
      child: Opacity(
        opacity: local,
        child: Transform.scale(scale: 0.6 + 0.4 * local, child: child),
      ),
    );
  }
}

/// Avatar d'un membre sur le cadran.
class DaretDialAvatar extends StatelessWidget {
  final String label;
  final DialSlot slot;
  final bool isMe;
  const DaretDialAvatar({super.key, required this.label, required this.slot, this.isMe = false});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isCurrent = slot == DialSlot.current;
    final size = isCurrent ? DaretDial.currentAvatarSize : DaretDial.avatarSize;
    final (Color bg, Color fg, Border? border) = switch (slot) {
      DialSlot.current => (c.saffron, c.onSaffron, null),
      DialSlot.done => (c.progress, c.onMajorelle, null),
      DialSlot.upcoming when isMe => (c.surface, c.accentText, Border.all(color: c.accentText, width: 2)),
      DialSlot.upcoming => (c.surface, c.textMuted, Border.all(color: c.border)),
    };
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: border,
        boxShadow: isCurrent
            ? [BoxShadow(color: c.saffron.withValues(alpha: 0.25), spreadRadius: 5)]
            : null,
      ),
      child: Text(
        label,
        maxLines: 1,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: fg, height: 1),
      ),
    );
  }
}

class _CenterLabel extends StatelessWidget {
  final DaretDial dial;

  /// Avancement de l'animation d'entrée : le tour et la cagnotte comptent avec l'arc.
  final double t;
  const _CenterLabel({required this.dial, required this.t});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final n = dial.members.length;
    final current = dial.currentRound;
    final finished = current != null && current > n;
    final shown = current == null ? 0 : (finished ? n : current);
    final big = TextStyle(
      fontFamily: AppFonts.display,
      fontFeatures: AppFonts.tabular,
      fontSize: 44,
      fontWeight: FontWeight.w800,
      letterSpacing: -1.76,
      height: 1,
      color: c.textPrimary,
    );
    final caption = TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.textMuted, height: 1.3);
    final String? line = finished
        ? 'Tous les tours versés'
        : current == null
            ? 'Pas encore commencé'
            : (dial.beneficiaryName != null ? '${dial.beneficiaryName} reçoit' : null);

    return SizedBox(
      width: DaretDial.discRadius * 2,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('TOUR', style: context.text.labelSmall!.copyWith(letterSpacing: 1.32)),
          const SizedBox(height: 2),
          Text.rich(
            TextSpan(children: [
              TextSpan(text: '${(shown * t).round()}'),
              TextSpan(
                text: '/$n',
                style: big.copyWith(fontSize: 20, letterSpacing: -0.4, color: c.textFaint),
              ),
            ]),
            style: big,
          ),
          if (line != null) ...[
            const SizedBox(height: 6),
            Text(line, style: caption, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
          if (dial.amount != null && !finished && current != null) ...[
            const SizedBox(height: 2),
            AmountText(t >= 1 ? dial.amount! : (dial.amount! * t).roundToDouble(), size: 17),
          ],
        ],
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  final double progress;
  final Color track;
  final Color arc;
  final Color disc;

  const _DialPainter({required this.progress, required this.track, required this.arc, required this.disc});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    canvas.drawCircle(
      center,
      DaretDial.ringRadius,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: DaretDial.ringRadius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        Paint()
          ..color = arc
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.drawCircle(center, DaretDial.discRadius, Paint()..color = disc);
  }

  @override
  bool shouldRepaint(covariant _DialPainter old) =>
      old.progress != progress || old.track != track || old.arc != arc || old.disc != disc;
}
