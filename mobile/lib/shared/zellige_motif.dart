import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Étoile zellige à 8 branches : deux carrés superposés (l'un tourné de 45°),
/// une paire plus petite et un cercle central. Dessinée dans un repère 100×100.
class ZelligeMotifPainter extends CustomPainter {
  final Color color;

  /// Version pleine (icône "Votre tour") : grands carrés remplis et trou central.
  final bool filled;

  /// Couleur du disque central en version pleine (le fond de la carte).
  final Color? holeColor;

  const ZelligeMotifPainter({required this.color, this.filled = false, this.holeColor});

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height) / 100;
    canvas.save();
    canvas.translate((size.width - 100 * s) / 2, (size.height - 100 * s) / 2);
    canvas.scale(s);

    void square(double inset, Paint p) {
      final rect = Rect.fromLTRB(inset, inset, 100 - inset, 100 - inset);
      canvas.drawRect(rect, p);
      canvas.save();
      canvas.translate(50, 50);
      canvas.rotate(math.pi / 4);
      canvas.translate(-50, -50);
      canvas.drawRect(rect, p);
      canvas.restore();
    }

    if (filled) {
      square(22, Paint()..color = color);
      if (holeColor != null) canvas.drawCircle(const Offset(50, 50), 11, Paint()..color = holeColor!);
    } else {
      final p = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;
      square(20, p);
      square(32, p);
      canvas.drawCircle(const Offset(50, 50), 9, p);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant ZelligeMotifPainter old) =>
      old.color != color || old.filled != filled || old.holeColor != holeColor;
}

/// Grand motif en filigrane, calé dans le coin supérieur droit d'une carte majorelle.
/// À placer en premier enfant d'un `Stack` dont le parent découpe ses bords.
class ZelligeCorner extends StatelessWidget {
  final double size;
  const ZelligeCorner({super.key, this.size = 230});

  @override
  Widget build(BuildContext context) => Positioned(
        right: -size * 0.304,
        top: -size * 0.26,
        child: ExcludeSemantics(
          child: CustomPaint(
            size: Size.square(size),
            painter: ZelligeMotifPainter(color: context.colors.onMajorelle.withValues(alpha: 0.14)),
          ),
        ),
      );
}

/// Étoile safran pleine : icône "Votre tour".
class ZelligeStar extends StatelessWidget {
  final double size;
  final Color? holeColor;
  const ZelligeStar({super.key, this.size = 34, this.holeColor});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(
          size: Size.square(size),
          painter: ZelligeMotifPainter(
            color: context.colors.saffron,
            filled: true,
            holeColor: holeColor ?? context.colors.surface,
          ),
        ),
      );
}

/// Carte hero majorelle : dégradé tonal à 135°, rayon 28, motif zellige en coin.
class HeroCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  const HeroCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.radius = 28,
  });

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: context.colors.heroGradient),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              const ZelligeCorner(),
              DefaultTextStyle.merge(
                style: TextStyle(color: context.colors.onMajorelle),
                child: Padding(padding: padding, child: child),
              ),
            ],
          ),
        ),
      );
}
