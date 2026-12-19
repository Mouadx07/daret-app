import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Carte "ticket" : lignes séparées par des tirets, une ligne de découpe avec deux
/// encoches latérales, puis un pied (note de score, QR du reçu…).
class TicketCard extends StatelessWidget {
  final List<TicketRow> rows;
  final Widget footer;
  final EdgeInsetsGeometry footerPadding;

  const TicketCard({
    super.key,
    required this.rows,
    required this.footer,
    this.footerPadding = const EdgeInsets.fromLTRB(18, 8, 18, 18),
  });

  static const double radius = 22;
  static const double notch = 10;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(radius)),
          ),
          child: Column(
            children: [
              // La dernière ligne n'a pas de tirets : la découpe suit.
              for (var i = 0; i < rows.length; i++) rows[i].copyWith(last: i == rows.length - 1),
            ],
          ),
        ),
        // Ligne de découpe : bande de surface percée de deux demi-cercles.
        SizedBox(
          height: notch * 2,
          child: CustomPaint(painter: _NotchPainter(surface: c.surface, dash: c.track)),
        ),
        Container(
          padding: footerPadding,
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(radius)),
          ),
          child: footer,
        ),
      ],
    );
  }
}

/// Ligne du ticket : libellé atténué à gauche, valeur en gras à droite, tirets dessous.
class TicketRow extends StatelessWidget {
  final String label;
  final String value;
  final bool tabular;
  final Color? valueColor;
  final bool last;

  const TicketRow({
    super.key,
    required this.label,
    required this.value,
    this.tabular = false,
    this.valueColor,
    this.last = false,
  });

  TicketRow copyWith({bool? last}) => TicketRow(
        key: key,
        label: label,
        value: value,
        tabular: tabular,
        valueColor: valueColor,
        last: last ?? this.last,
      );

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MergeSemantics(
      child: SizedBox(
        height: 46,
        child: Stack(
          children: [
            Positioned.fill(
              child: Row(
                children: [
                  Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.textMuted)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      value,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: tabular ? AppFonts.display : AppFonts.body,
                        fontFeatures: AppFonts.tabular,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: valueColor ?? c.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (!last)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: DashedLine(color: c.track, thickness: 1, dash: 3, gap: 3),
              ),
          ],
        ),
      ),
    );
  }
}

/// Trait horizontal en tirets.
class DashedLine extends StatelessWidget {
  final Color color;
  final double thickness;
  final double dash;
  final double gap;

  const DashedLine({super.key, required this.color, this.thickness = 1, this.dash = 4, this.gap = 4});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: thickness,
        width: double.infinity,
        child: CustomPaint(painter: _DashPainter(color: color, thickness: thickness, dash: dash, gap: gap)),
      );
}

class _DashPainter extends CustomPainter {
  final Color color;
  final double thickness;
  final double dash;
  final double gap;

  const _DashPainter({required this.color, required this.thickness, required this.dash, required this.gap});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = thickness;
    final y = size.height / 2;
    for (double x = 0; x < size.width; x += dash + gap) {
      canvas.drawLine(Offset(x, y), Offset((x + dash).clamp(0, size.width), y), p);
    }
  }

  @override
  bool shouldRepaint(covariant _DashPainter old) =>
      old.color != color || old.thickness != thickness || old.dash != dash || old.gap != gap;
}

class _NotchPainter extends CustomPainter {
  final Color surface;
  final Color dash;

  const _NotchPainter({required this.surface, required this.dash});

  @override
  void paint(Canvas canvas, Size size) {
    const r = TicketCard.notch;
    final cy = size.height / 2;
    final band = Path()..addRect(Offset.zero & size);
    final holes = Path()
      ..addOval(Rect.fromCircle(center: Offset(0, cy), radius: r))
      ..addOval(Rect.fromCircle(center: Offset(size.width, cy), radius: r));
    canvas.drawPath(Path.combine(PathOperation.difference, band, holes), Paint()..color = surface);

    final p = Paint()
      ..color = dash
      ..strokeWidth = 2;
    const start = 18.0;
    final end = size.width - 18;
    for (double x = start; x < end; x += 10) {
      canvas.drawLine(Offset(x, cy), Offset((x + 6).clamp(start, end), cy), p);
    }
  }

  @override
  bool shouldRepaint(covariant _NotchPainter old) => old.surface != surface || old.dash != dash;
}
