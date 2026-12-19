import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../shared/zellige_motif.dart';

/// Écran de démarrage, le temps de vérifier la session : étoile zellige et nom de l'application.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  late final Animation<double> _t = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _ctrl.value = 1;
    } else {
      _ctrl.forward();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      body: Semantics(
        label: 'Daret, chargement',
        excludeSemantics: true,
        child: Center(
          child: AnimatedBuilder(
            animation: _t,
            builder: (context, child) {
              final t = _t.value;
              return Opacity(
                opacity: t,
                child: Transform.translate(offset: Offset(0, 12 * (1 - t)), child: child),
              );
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: c.majorelle, shape: BoxShape.circle),
                  child: ZelligeStar(size: 56, holeColor: c.majorelle),
                ),
                const SizedBox(height: 22),
                Text('Daret', style: context.text.headlineLarge!.copyWith(fontSize: 40, letterSpacing: -1.2)),
                const SizedBox(height: 4),
                Text('Épargne collective, en toute confiance', style: context.text.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
