import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme.dart';
import 'icon_circle_button.dart';

/// En-tête des écrans secondaires : bouton retour circulaire, titre 21/800,
/// sous-titre optionnel et boutons icônes à droite.
class ScreenHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;

  /// Par défaut : retour à l'écran précédent, ou à l'accueil s'il n'y en a pas.
  final VoidCallback? onBack;

  /// Croix au lieu du chevron (fin d'un parcours, ex. après une création).
  final bool close;

  const ScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.onBack,
    this.close = false,
  });

  @override
  Widget build(BuildContext context) {
    final back = onBack ?? () => context.canPop() ? context.pop() : context.go('/');
    return Row(
      children: [
        IconCircleButton(
          icon: close ? Icons.close_rounded : Icons.chevron_left_rounded,
          iconSize: close ? 20 : 24,
          tooltip: close ? 'Fermer' : 'Retour',
          onPressed: back,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Semantics(
            header: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleLarge!.copyWith(fontSize: 21, letterSpacing: -0.21),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall,
                  ),
              ],
            ),
          ),
        ),
        for (final a in actions) ...[const SizedBox(width: 8), a],
      ],
    );
  }
}

/// Titre des écrans principaux (onglets) : 28/800, action optionnelle à droite.
class PageTitle extends StatelessWidget {
  final String title;
  final String? caption;
  final Widget? trailing;
  const PageTitle({super.key, required this.title, this.caption, this.trailing});

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (caption != null) ...[
                  Text(
                    caption!,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: context.colors.textMuted),
                  ),
                  const SizedBox(height: 2),
                ],
                Semantics(header: true, child: Text(title, style: context.text.headlineMedium)),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      );
}

/// Micro-label en capitales (11/800, espacement 1.3), pour titrer un groupe.
class MicroLabel extends StatelessWidget {
  final String text;
  final Color? color;
  const MicroLabel(this.text, {super.key, this.color});

  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        child: Text(
          text.toUpperCase(),
          style: context.text.labelSmall!.copyWith(color: color),
        ),
      );
}
