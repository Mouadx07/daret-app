import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Carte de surface, sans ombre. Rayon 20 pour les cartes et lignes, 18 pour les cartes d'info.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final bool bordered;
  final Color? color;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 20,
    this.onTap,
    this.bordered = false,
    this.color,
  });

  /// Carte d'information (rayon 18).
  const AppCard.info({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.bordered = false,
    this.color,
  }) : radius = 18;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: bordered ? BorderSide(color: c.border) : BorderSide.none,
    );
    return Material(
      color: color ?? c.surface,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Ligne de menu : icône dans un cercle, titre, sous-titre et élément de fin
/// (chevron par défaut quand la ligne est cliquable).
class MenuRow extends StatelessWidget {
  final Widget leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? titleColor;

  const MenuRow({
    super.key,
    required this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          leading,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleSmall!.copyWith(color: titleColor)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.text.bodySmall),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing ??
              (onTap != null ? Icon(Icons.chevron_right_rounded, size: 22, color: c.textFaint) : const SizedBox()),
        ],
      ),
    );
  }
}

/// Tuile de statistique : libellé atténué, valeur en police d'affichage, légende optionnelle.
class StatTile extends StatelessWidget {
  final String label;
  final Widget value;
  final String? caption;
  const StatTile({super.key, required this.label, required this.value, this.caption});

  /// Valeur numérique simple (nombre de comptes, de darets…).
  factory StatTile.number({Key? key, required String label, required int value, String? caption}) => StatTile(
        key: key,
        label: label,
        caption: caption,
        value: _NumberValue(value),
      );

  @override
  Widget build(BuildContext context) => AppCard.info(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.bodySmall),
            const SizedBox(height: 6),
            FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: value),
            if (caption != null) ...[
              const SizedBox(height: 3),
              Text(
                caption!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall!.copyWith(fontSize: 11.5, color: context.colors.textFaint),
              ),
            ],
          ],
        ),
      );
}

class _NumberValue extends StatelessWidget {
  final int value;
  const _NumberValue(this.value);

  @override
  Widget build(BuildContext context) => Text(
        '$value',
        style: TextStyle(
          fontFamily: AppFonts.display,
          fontFeatures: AppFonts.tabular,
          fontSize: 24,
          fontWeight: FontWeight.w800,
          height: 1.1,
          letterSpacing: -0.4,
          color: context.colors.textPrimary,
        ),
      );
}
