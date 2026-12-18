import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Petit cadran des lignes de liste (48 px) : un point par membre sur un cercle.
/// Daret en cours : tours versés, tour en cours (safran), place de l'utilisateur.
/// Daret ouverte : places prises pleines, places libres en pointillés.
class MiniDial extends StatelessWidget {
  final int total;

  /// Tour en cours (à partir de 1). `null` pour une daret ouverte ou pas commencée.
  final int? currentRound;

  /// Position de l'utilisateur dans l'ordre de passage.
  final int? myPosition;

  /// Daret ouverte : on affiche les inscriptions au lieu des tours.
  final bool open;

  /// Nombre de membres inscrits (daret ouverte).
  final int registered;

  const MiniDial({
    super.key,
    required this.total,
    this.currentRound,
    this.myPosition,
    this.open = false,
    this.registered = 0,
  });

  const MiniDial.open({super.key, required this.total, required this.registered})
      : open = true,
        currentRound = null,
        myPosition = null;

  static const double size = 48;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final current = currentRound;
    final showNumber = !open && current != null && current <= total;
    final label = open
        ? '$registered sur $total inscrits'
        : showNumber
            ? 'Tour $current sur $total'
            : '$total membres';
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _MiniDialPainter(
            total: total,
            current: current,
            myPosition: myPosition,
            open: open,
            registered: registered,
            colors: c,
          ),
          child: showNumber
              ? Center(
                  child: Text(
                    '$current',
                    style: TextStyle(
                      fontFamily: AppFonts.display,
                      fontFeatures: AppFonts.tabular,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      height: 1,
                      color: c.textPrimary,
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

class _MiniDialPainter extends CustomPainter {
  final int total;
  final int? current;
  final int? myPosition;
  final bool open;
  final int registered;
  final AppColors colors;

  const _MiniDialPainter({
    required this.total,
    required this.current,
    required this.myPosition,
    required this.open,
    required this.registered,
    required this.colors,
  });

  static const _ring = 18.0;
  static const _dot = 3.2;
  static const _currentDot = 4.6;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    canvas.drawCircle(
      center,
      _ring,
      Paint()
        ..color = colors.divider
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    if (total <= 0) return;

    final fill = Paint();
    final stroke = Paint()..style = PaintingStyle.stroke;

    for (var i = 0; i < total; i++) {
      final angle = -math.pi / 2 + 2 * math.pi * i / total;
      final p = center + Offset(math.cos(angle), math.sin(angle)) * _ring;
      final position = i + 1;

      if (open) {
        if (i < registered) {
          canvas.drawCircle(p, _dot, fill..color = colors.textPrimary);
        } else {
          _dashedCircle(canvas, p, _dot, stroke..color = colors.textFaint..strokeWidth = 1.4);
        }
        continue;
      }

      final cur = current;
      if (cur != null && position == cur) {
        canvas.drawCircle(p, _currentDot, fill..color = colors.saffron);
      } else if (cur != null && position < cur) {
        canvas.drawCircle(p, _dot, fill..color = colors.progress);
      } else if (position == myPosition) {
        canvas.drawCircle(p, _dot, stroke..color = colors.accentText..strokeWidth = 1.6);
      } else {
        canvas.drawCircle(p, _dot, fill..color = colors.upcoming);
      }
    }
  }

  /// Cercle en pointillés (tirets de 2 px espacés de 2 px).
  void _dashedCircle(Canvas canvas, Offset c, double r, Paint paint) {
    final circumference = 2 * math.pi * r;
    final count = (circumference / 4).floor();
    final step = 2 * math.pi / count;
    final dash = step / 2;
    final rect = Rect.fromCircle(center: c, radius: r);
    for (var k = 0; k < count; k++) {
      canvas.drawArc(rect, -math.pi / 2 + k * step, dash, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _MiniDialPainter old) =>
      old.total != total ||
      old.current != current ||
      old.myPosition != myPosition ||
      old.open != open ||
      old.registered != registered ||
      old.colors != colors;
}
