import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Bouton icône circulaire (surface, bordure 1 px), avec pastille safran optionnelle
/// pour signaler du non-lu.
class IconCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final double size;
  final double iconSize;
  final bool badge;

  const IconCircleButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.size = 44,
    this.iconSize = 20,
    this.badge = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        excludeSemantics: true,
        child: Material(
          color: c.surface,
          shape: CircleBorder(side: BorderSide(color: c.border)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox(
              width: size,
              height: size,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(icon, size: iconSize, color: c.textPrimary),
                  if (badge)
                    Positioned(
                      top: size * 0.24,
                      right: size * 0.26,
                      child: UnreadDot(borderColor: c.surface),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Point safran de non-lu, 8 px avec un liseré de la couleur du fond.
class UnreadDot extends StatelessWidget {
  final Color borderColor;
  const UnreadDot({super.key, required this.borderColor});

  @override
  Widget build(BuildContext context) => Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: context.colors.saffron,
          shape: BoxShape.circle,
          border: Border.all(color: borderColor, width: 2),
        ),
      );
}
