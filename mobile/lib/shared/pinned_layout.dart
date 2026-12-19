import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Contenu défilant en haut, action fixée en bas de l'écran.
class PinnedBottomLayout extends StatelessWidget {
  final List<Widget> items;
  final Widget bottom;
  const PinnedBottomLayout({super.key, required this.items, required this.bottom});

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(16, pad.top + 16, 16, 16),
            children: items,
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, math.max(pad.bottom, 16) + 12),
          child: bottom,
        ),
      ],
    );
  }
}
