import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'status.dart';

/// Ton du score de fiabilité : très fiable, moyen, à surveiller.
({String label, PillTone tone}) scoreLevel(double score) => score >= 80
    ? (label: 'Très fiable', tone: PillTone.success)
    : score >= 50
        ? (label: 'Moyen', tone: PillTone.saffron)
        : (label: 'À surveiller', tone: PillTone.danger);

/// Anneau du score de fiabilité : piste `track`, arc `progress` (safran ou rouge
/// quand le score baisse), score au centre en chiffres tabulaires.
class ScoreRing extends StatelessWidget {
  final double score;
  final double size;
  final double stroke;

  /// Affiche « /100 » après le score (masqué sur les petits anneaux).
  final bool showMax;
  const ScoreRing({super.key, required this.score, this.size = 96, this.stroke = 8, this.showMax = true});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = score >= 80
        ? c.progress
        : score >= 50
            ? c.saffron
            : c.danger;
    return Semantics(
      label: 'Score de fiabilité ${score.toStringAsFixed(0)} sur 100',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: RingGaugePainter(
            progress: score / 100,
            activeColor: color,
            trackColor: c.track,
            strokeWidth: stroke,
          ),
          child: Center(
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: score.toStringAsFixed(0)),
                if (showMax)
                  TextSpan(
                    text: '/100',
                    style: TextStyle(
                        fontSize: size * 0.13, fontWeight: FontWeight.w600, color: c.textFaint, letterSpacing: 0),
                  ),
              ]),
              style: TextStyle(
                fontFamily: AppFonts.display,
                fontFeatures: AppFonts.tabular,
                fontSize: size * (showMax ? 0.27 : 0.3),
                fontWeight: FontWeight.w800,
                height: 1,
                letterSpacing: -size * 0.01,
                color: c.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Anneau de progression : piste complète puis arc à bouts ronds depuis midi.
class RingGaugePainter extends CustomPainter {
  final double progress;
  final Color activeColor;
  final Color trackColor;
  final double strokeWidth;

  const RingGaugePainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
    this.strokeWidth = 10,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, paint..color = trackColor);
    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    if (sweep > 0) {
      canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius), -math.pi / 2, sweep, false, paint..color = activeColor);
    }
  }

  @override
  bool shouldRepaint(covariant RingGaugePainter old) =>
      old.progress != progress ||
      old.activeColor != activeColor ||
      old.trackColor != trackColor ||
      old.strokeWidth != strokeWidth;
}
