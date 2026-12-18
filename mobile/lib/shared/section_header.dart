import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'buttons.dart';

/// Titre de section (20/800) avec lien optionnel à droite ("Tout voir").
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry? padding;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.padding,
  });

  @override
  Widget build(BuildContext context) => Padding(
        // Le lien a 8 px de marge interne : on la reprend sur le bord droit.
        padding: padding ?? EdgeInsets.fromLTRB(20, 20, actionLabel != null && onAction != null ? 12 : 20, 10),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(title, style: context.text.titleLarge),
              ),
            ),
            if (actionLabel != null && onAction != null) LinkButton(label: actionLabel!, onPressed: onAction),
          ],
        ),
      );
}
