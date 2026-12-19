import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../shared/screen_header.dart';
import '../../shared/zellige_motif.dart';

/// Carte majorelle des écrans d'accès : étoile zellige, titre et accroche.
class AuthHero extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String message;
  final bool compact;

  const AuthHero({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.message,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return HeroCard(
      padding: EdgeInsets.fromLTRB(22, compact ? 20 : 26, 22, compact ? 20 : 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ZelligeStar(size: compact ? 34 : 46, holeColor: c.majorelle),
          SizedBox(height: compact ? 14 : 22),
          MicroLabel(eyebrow, color: c.onMajorelle.withValues(alpha: 0.72)),
          const SizedBox(height: 6),
          Text(
            title,
            style: (compact ? context.text.headlineSmall : context.text.headlineLarge)!.copyWith(color: c.onMajorelle),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.w500, height: 1.4, color: c.onMajorelle.withValues(alpha: 0.86)),
          ),
        ],
      ),
    );
  }
}

/// Mise en page des écrans d'accès : défilement, largeur limitée sur grand écran.
class AuthLayout extends StatelessWidget {
  final List<Widget> children;
  const AuthLayout({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: ListView(
            padding: EdgeInsets.fromLTRB(16, pad.top + 16, 16, pad.bottom + 24),
            children: children,
          ),
        ),
      ),
    );
  }
}
