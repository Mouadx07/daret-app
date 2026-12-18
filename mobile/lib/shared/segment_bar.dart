import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Barre de collecte : un segment par membre (payé = `progress`, non payé = `track`).
class SegmentBar extends StatelessWidget {
  final int total;
  final int filled;
  final double height;
  final double gap;

  const SegmentBar({super.key, required this.total, required this.filled, this.height = 8, this.gap = 4});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final n = total < 1 ? 1 : total;
    return Semantics(
      label: '$filled sur $total ont payé',
      excludeSemantics: true,
      child: Row(
        children: [
          for (var i = 0; i < n; i++) ...[
            if (i > 0) SizedBox(width: gap),
            Expanded(
              child: Container(
                height: height,
                decoration: BoxDecoration(
                  color: i < filled ? c.progress : c.track,
                  borderRadius: BorderRadius.circular(height / 2),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
