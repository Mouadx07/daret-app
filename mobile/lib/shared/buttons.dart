import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';

/// Cercle avec flèche : la signature "aller" de l'application.
class GoArrow extends StatelessWidget {
  final double size;
  final Color background;
  final Color foreground;
  const GoArrow({super.key, required this.size, required this.background, required this.foreground});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        child: Icon(Icons.arrow_forward_rounded, size: 20, color: foreground),
      );
}

/// Base commune : surface arrondie cliquable, atténuée quand elle est désactivée.
class _Pressable extends StatelessWidget {
  final Color color;
  final BorderRadius radius;
  final BorderSide side;
  final VoidCallback? onTap;
  final Widget child;
  final String? semanticLabel;

  const _Pressable({
    required this.color,
    required this.radius,
    required this.onTap,
    required this.child,
    this.side = BorderSide.none,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        enabled: onTap != null,
        label: semanticLabel,
        excludeSemantics: semanticLabel != null,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: onTap == null ? 0.5 : 1,
          child: Material(
            color: color,
            shape: RoundedRectangleBorder(borderRadius: radius, side: side),
            clipBehavior: Clip.antiAlias,
            child: InkWell(onTap: onTap, child: child),
          ),
        ),
      );
}

/// Action principale : fond majorelle, 70 de haut, libellé + ligne de contexte,
/// montant optionnel et cercle blanc avec flèche.
class ActionButton extends StatelessWidget {
  final String label;
  final String? subtitle;
  final double? amount;
  final VoidCallback? onPressed;
  final bool loading;

  const ActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.subtitle,
    this.amount,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final semantic = [label, if (subtitle != null) subtitle!, if (amount != null) formatMad(amount!)].join(', ');
    return _Pressable(
      color: c.majorelle,
      radius: BorderRadius.circular(24),
      onTap: loading ? null : onPressed,
      semanticLabel: semantic,
      child: SizedBox(
        height: 70,
        child: Padding(
          padding: const EdgeInsets.only(left: 20, right: 11),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: c.onMajorelle, height: 1.25),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: c.onMajorelle.withValues(alpha: 0.78),
                          height: 1.25,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (amount != null) ...[
                const SizedBox(width: 12),
                Text(
                  formatMad(amount!),
                  style: TextStyle(
                    fontFamily: AppFonts.display,
                    fontFeatures: AppFonts.tabular,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.18,
                    color: c.onMajorelle,
                  ),
                ),
              ],
              const SizedBox(width: 12),
              loading
                  ? Container(
                      width: 48,
                      height: 48,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: c.onMajorelle, shape: BoxShape.circle),
                      child: CircularProgressIndicator(strokeWidth: 2.4, color: c.majorelle),
                    )
                  : GoArrow(size: 48, background: c.onMajorelle, foreground: c.majorelle),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bouton blanc posé sur la carte majorelle : libellé majorelle à gauche,
/// cercle majorelle avec flèche blanche à droite.
class OnMajorelleButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const OnMajorelleButton({super.key, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return _Pressable(
      color: c.onMajorelle,
      radius: BorderRadius.circular(20),
      onTap: onPressed,
      semanticLabel: label,
      child: SizedBox(
        height: 58,
        child: Padding(
          padding: const EdgeInsets.only(left: 20, right: 7),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: c.majorelle),
                ),
              ),
              GoArrow(size: 44, background: c.majorelle, foreground: c.onMajorelle),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bouton icône secondaire à côté d'un [OnMajorelleButton] : 58×58, bordure blanche à 35 %.
class OnMajorelleIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const OnMajorelleIconButton({super.key, required this.icon, required this.tooltip, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tooltip(
      message: tooltip,
      child: _Pressable(
        color: c.onMajorelle.withValues(alpha: 0),
        radius: BorderRadius.circular(20),
        side: BorderSide(color: c.onMajorelle.withValues(alpha: 0.35)),
        onTap: onPressed,
        semanticLabel: tooltip,
        child: SizedBox(
          width: 58,
          height: 58,
          child: Icon(icon, size: 20, color: c.onMajorelle),
        ),
      ),
    );
  }
}

/// Tuile d'action secondaire (Créer / Rejoindre). `inverse` : fond sombre (la première tuile).
class ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool inverse;

  const ActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.inverse = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = inverse ? c.onInverse : c.textPrimary;
    return _Pressable(
      color: inverse ? c.inverse : c.surface,
      radius: BorderRadius.circular(20),
      side: inverse ? BorderSide.none : BorderSide(color: c.border),
      onTap: onTap,
      semanticLabel: '$title, $subtitle',
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: inverse ? c.onInverse.withValues(alpha: 0.12) : c.primarySoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: inverse ? c.onInverse : c.accentText),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: fg, height: 1.3),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      height: 1.3,
                      color: inverse ? c.onInverse.withValues(alpha: 0.72) : c.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lien texte (accentText 13/700, sans soulignement). `danger` pour une action destructive.
class LinkButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool danger;
  final double fontSize;

  const LinkButton({super.key, required this.label, required this.onPressed, this.danger = false, this.fontSize = 13});

  const LinkButton.danger({super.key, required this.label, required this.onPressed, this.fontSize = 14})
      : danger = true;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = danger ? c.danger : c.accentText;
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        minimumSize: const Size(48, 36),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700, fontFamily: AppFonts.body),
      ),
      child: Text(label),
    );
  }
}

/// Petit bouton en pilule (40 de haut) pour les actions dans une carte
/// (accepter une demande, classer un litige). Majorelle, ou `inverse`.
class CompactButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool inverse;

  const CompactButton({super.key, required this.label, required this.onPressed, this.icon, this.inverse = false});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = inverse ? c.onInverse : c.onMajorelle;
    return _Pressable(
      color: inverse ? c.inverse : c.majorelle,
      radius: BorderRadius.circular(999),
      onTap: onPressed,
      semanticLabel: label,
      child: SizedBox(
        height: 40,
        child: Padding(
          padding: EdgeInsets.fromLTRB(icon == null ? 18 : 14, 0, 18, 0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 18, color: fg), const SizedBox(width: 6)],
              Text(label, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}
