import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../shared/status.dart';
import '../../shared/widgets.dart';
import '../home/home_screen.dart';
import 'darets_repository.dart';
import 'models.dart';

class PayArgs {
  final int cycleId;
  final int daretId;
  final String daretNom;
  final double montant;
  final DateTime dateEcheance;
  final String statut;
  final double currentScore;
  final bool isDemo;

  const PayArgs({
    required this.cycleId,
    required this.daretId,
    required this.daretNom,
    required this.montant,
    required this.dateEcheance,
    required this.statut,
    required this.currentScore,
    this.isDemo = false,
  });
}

/// Écran de confirmation de paiement simulé + état retard (Écran 20) + animation de succès.
class PayScreen extends ConsumerStatefulWidget {
  final PayArgs args;
  const PayScreen({super.key, required this.args});

  @override
  ConsumerState<PayScreen> createState() => _PayScreenState();
}

class _PayScreenState extends ConsumerState<PayScreen> {
  bool _loading = false;
  bool _paidSuccess = false;

  Future<void> _pay() async {
    if (widget.args.isDemo) {
      setState(() => _paidSuccess = true);
      await Future.delayed(const Duration(milliseconds: 900));
      if (mounted) context.pop();
      return;
    }

    setState(() => _loading = true);
    ContributionItem? paid;
    final ok = await runAction(context, () async {
      paid = await ref.read(repoProvider).pay(widget.args.cycleId);
    });
    if (mounted) setState(() => _loading = false);
    if (ok && paid != null) {
      setState(() => _paidSuccess = true);
      ref.invalidate(dashboardProvider);
      ref.invalidate(homeDaretsProvider);
      ref.invalidate(daretProvider(widget.args.daretId));
      ref.invalidate(cyclesProvider(widget.args.daretId));
      ref.invalidate(contributionsProvider);
      await Future.delayed(const Duration(milliseconds: 850));
      if (mounted) context.pushReplacement('/receipt/${paid!.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_paidSuccess) {
      return Scaffold(
        body: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.4, end: 1.0),
            duration: const Duration(milliseconds: 450),
            curve: Curves.elasticOut,
            builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(color: context.colors.successSoft, shape: BoxShape.circle),
                  child: Icon(Icons.check_rounded, color: context.colors.success, size: 48),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Paiement confirmé !',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  '${formatMad(widget.args.montant)} · ${widget.args.daretNom}',
                  style: TextStyle(fontSize: 13, color: context.colors.textMuted),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final a = widget.args;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(a.dateEcheance.year, a.dateEcheance.month, a.dateEcheance.day);
    final lateDays = today.difference(due).inDays;
    final isLate = a.statut == 'EN_RETARD' || lateDays > 0;
    final projectedScore = (a.currentScore - (lateDays > 3 ? 5 : 0)).clamp(0, 100);

    return Scaffold(
      appBar: AppBar(title: const Text('Payer ma cotisation')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isLate) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.colors.dangerSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.notifications_active_outlined, color: context.colors.danger, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lateDays > 0 ? 'Cotisation en retard de $lateDays jours' : 'Cotisation en retard',
                            style: TextStyle(color: context.colors.danger, fontWeight: FontWeight.w700, fontSize: 13),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Échéance dépassée le ${formatDate(a.dateEcheance)}.',
                            style: TextStyle(color: context.colors.danger, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text('Montant à verser', style: TextStyle(fontSize: 13, color: context.colors.textMuted)),
                    const SizedBox(height: 8),
                    Text(
                      formatMad(a.montant),
                      style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    StatusPill(
                      label: isLate ? 'En retard' : 'Paiement simulé',
                      tone: isLate ? PillTone.danger : PillTone.saffron,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${a.daretNom} · échéance ${formatDate(a.dateEcheance)}',
                      style: TextStyle(fontSize: 12, color: context.colors.textMuted),
                    ),
                  ],
                ),
              ),
            ),
            if (isLate) ...[
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('Score de fiabilité', style: TextStyle(fontSize: 13, color: context.colors.textMuted)),
                          const Spacer(),
                          Text(
                            '${a.currentScore.toStringAsFixed(0)} → ${projectedScore.toStringAsFixed(0)}',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Un malus de 5 points s'applique après 3 jours de retard. Aucun frais n'est facturé.",
                        style: TextStyle(fontSize: 12, color: context.colors.textMuted),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const Spacer(),
            FilledButton(
              onPressed: _loading ? null : _pay,
              child: Text(_loading ? 'Validation...' : (isLate ? 'Payer maintenant' : 'Confirmer le paiement (simulé)')),
            ),
          ],
        ),
      ),
    );
  }
}
