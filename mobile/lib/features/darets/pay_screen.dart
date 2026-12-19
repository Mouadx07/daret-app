import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../shared/amount_text.dart';
import '../../shared/app_card.dart';
import '../../shared/buttons.dart';
import '../../shared/icon_circle_button.dart';
import '../../shared/slide_to_confirm.dart';
import '../../shared/ticket_card.dart';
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

/// Confirmation du paiement simulé (ticket + glissière), puis écran de succès.
class PayScreen extends ConsumerStatefulWidget {
  final PayArgs args;
  const PayScreen({super.key, required this.args});

  @override
  ConsumerState<PayScreen> createState() => _PayScreenState();
}

class _PayScreenState extends ConsumerState<PayScreen> {
  bool _paid = false;
  ContributionItem? _contribution;

  Future<void> _pay() async {
    final a = widget.args;
    if (a.isDemo) {
      HapticFeedback.lightImpact();
      setState(() => _paid = true);
      return;
    }
    ContributionItem? paid;
    final ok = await runAction(context, () async {
      paid = await ref.read(repoProvider).pay(a.cycleId);
    });
    if (!ok || paid == null || !mounted) return;
    HapticFeedback.lightImpact();
    ref.invalidate(dashboardProvider);
    ref.invalidate(homeDaretsProvider);
    ref.invalidate(daretProvider(a.daretId));
    ref.invalidate(cyclesProvider(a.daretId));
    ref.invalidate(contributionsProvider);
    setState(() {
      _paid = true;
      _contribution = paid;
    });
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.args;
    // Tour, bénéficiaire et nombre de tours viennent du calendrier de la daret.
    final cycles = a.isDemo ? null : ref.watch(cyclesProvider(a.daretId)).valueOrNull;
    final cycle = cycles?.where((c) => c.id == a.cycleId).firstOrNull;
    final beneficiary = cycle == null ? null : shortNameOf(cycle.beneficiaireNom);

    return Scaffold(
      body: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 280),
        child: _paid
            ? _SuccessView(
                key: const ValueKey('succes'),
                args: a,
                cycle: cycle,
                beneficiary: beneficiary,
                contribution: _contribution,
              )
            : _ConfirmView(
                key: const ValueKey('confirmation'),
                args: a,
                cycle: cycle,
                totalRounds: cycles?.length,
                beneficiary: beneficiary,
                onConfirmed: _pay,
              ),
      ),
    );
  }
}

/// Ligne d'en-tête : bouton retour et titre.
class _TopBar extends StatelessWidget {
  final String title;
  final VoidCallback onBack;
  const _TopBar({required this.title, required this.onBack});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          IconCircleButton(icon: Icons.chevron_left_rounded, iconSize: 24, tooltip: 'Retour', onPressed: onBack),
          const SizedBox(width: 10),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleLarge!.copyWith(fontSize: 21, letterSpacing: -0.21),
              ),
            ),
          ),
        ],
      );
}

/// Contenu défilant en haut, action fixée en bas de l'écran.
class _PinnedBottomLayout extends StatelessWidget {
  final List<Widget> items;
  final Widget bottom;
  const _PinnedBottomLayout({required this.items, required this.bottom});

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

class _ConfirmView extends StatelessWidget {
  final PayArgs args;
  final CycleItem? cycle;
  final int? totalRounds;
  final String? beneficiary;
  final Future<void> Function() onConfirmed;

  const _ConfirmView({
    super.key,
    required this.args,
    required this.cycle,
    required this.totalRounds,
    required this.beneficiary,
    required this.onConfirmed,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final a = args;
    final days = daysUntil(a.dateEcheance);
    final lateDays = math.max(0, -days);
    final isLate = a.statut == 'EN_RETARD' || lateDays > 0;
    final score = a.currentScore.round();
    final projected = (a.currentScore - (lateDays > 3 ? 5 : 0)).clamp(0, 100).round();

    return _PinnedBottomLayout(
      items: [
        _TopBar(title: 'Confirmer le paiement', onBack: () => context.pop()),
        if (isLate) ...[
          const SizedBox(height: 18),
          AppCard.info(
            color: c.dangerSoft,
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.schedule_rounded, color: c.danger, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lateDays > 0
                            ? 'Cotisation en retard de $lateDays jour${lateDays > 1 ? 's' : ''}'
                            : 'Cotisation en retard',
                        style: TextStyle(color: c.danger, fontWeight: FontWeight.w800, fontSize: 13.5),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Échéance dépassée le ${formatLongDate(a.dateEcheance)}.',
                        style: TextStyle(color: c.danger, fontSize: 12.5, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        SizedBox(height: isLate ? 26 : 34),
        Column(
          children: [
            Text('Vous versez', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.textMuted)),
            const SizedBox(height: 6),
            AmountText(
              a.montant,
              size: 68,
              letterSpacing: -3.06,
              currencySize: 20,
              currencyColor: c.textMuted,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            if (beneficiary != null)
              Text.rich(
                TextSpan(children: [
                  const TextSpan(text: 'à la cagnotte de '),
                  TextSpan(
                    text: beneficiary,
                    style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w700),
                  ),
                ]),
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.textMuted),
              )
            else
              Text('à la cagnotte du tour', style: TextStyle(fontSize: 14, color: c.textMuted)),
          ],
        ),
        const SizedBox(height: 28),
        TicketCard(
          rows: [
            TicketRow(label: 'Daret', value: a.daretNom),
            if (cycle != null)
              TicketRow(
                label: 'Tour',
                value: totalRounds == null ? '${cycle!.numero}' : '${cycle!.numero} sur $totalRounds',
                tabular: true,
              ),
            TicketRow(
              label: 'Échéance',
              value: '${formatDayMonth(a.dateEcheance)} · ${dueInLabel(days)}',
              valueColor: isLate ? c.danger : null,
            ),
            const TicketRow(label: 'Mode', value: 'Paiement simulé'),
          ],
          footer: _ScoreNote(lateDays: lateDays, score: score, projected: projected),
        ),
      ],
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SlideToConfirm(
            semanticLabel: 'Glisser pour payer ${formatMad(a.montant)}',
            onConfirmed: onConfirmed,
          ),
          const SizedBox(height: 12),
          Text(
            "Aucun argent réel n'est débité : le paiement est simulé.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.textMuted),
          ),
        ],
      ),
    );
  }
}

/// Note de score en pied de ticket : à temps (vert), retard toléré (safran), malus (rouge).
class _ScoreNote extends StatelessWidget {
  final int lateDays;
  final int score;
  final int projected;
  const _ScoreNote({required this.lateDays, required this.score, required this.projected});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (Color bg, Color fg, IconData icon) = switch (lateDays) {
      0 => (c.successSoft, c.success, Icons.check_rounded),
      <= 3 => (c.saffronSoft, c.saffronSoftText, Icons.schedule_rounded),
      _ => (c.dangerSoft, c.danger, Icons.trending_down_rounded),
    };
    final strong = TextStyle(
      fontFamily: AppFonts.display,
      fontFeatures: AppFonts.tabular,
      color: c.textPrimary,
      fontWeight: FontWeight.w800,
    );
    final spans = switch (lateDays) {
      0 => [const TextSpan(text: 'Payé à temps : votre score reste à '), TextSpan(text: '$score/100', style: strong)],
      <= 3 => [
          const TextSpan(text: 'Retard toléré (3 jours au plus) : votre score reste à '),
          TextSpan(text: '$score/100', style: strong),
        ],
      _ => [
          const TextSpan(text: 'Malus de 5 points : votre score passera de '),
          TextSpan(text: '$score', style: strong),
          const TextSpan(text: ' à '),
          TextSpan(text: '$projected/100', style: strong),
          const TextSpan(text: '. Aucun frais.'),
        ],
    };
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          child: Icon(icon, size: 16, color: fg),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(children: spans),
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c.textMuted, height: 1.35),
          ),
        ),
      ],
    );
  }
}

class _SuccessView extends StatelessWidget {
  final PayArgs args;
  final CycleItem? cycle;
  final String? beneficiary;
  final ContributionItem? contribution;

  const _SuccessView({
    super.key,
    required this.args,
    required this.cycle,
    required this.beneficiary,
    required this.contribution,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final a = args;
    final details = [if (cycle != null) 'Tour ${cycle!.numero}', a.daretNom].join(' · ');
    return _PinnedBottomLayout(
      items: [
        const SizedBox(height: 80),
        const Center(child: AnimatedCheck()),
        const SizedBox(height: 24),
        Text('Paiement confirmé', textAlign: TextAlign.center, style: context.text.headlineMedium),
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(children: [
            TextSpan(
              text: formatMad(a.montant),
              style: TextStyle(
                fontFamily: AppFonts.display,
                fontFeatures: AppFonts.tabular,
                fontWeight: FontWeight.w800,
                color: c.textPrimary,
              ),
            ),
            TextSpan(text: beneficiary == null ? ' versés à la cagnotte' : ' versés à la cagnotte de $beneficiary'),
          ]),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.textMuted),
        ),
        const SizedBox(height: 4),
        Text(details, textAlign: TextAlign.center, style: context.text.bodySmall),
      ],
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (contribution != null)
            ActionButton(
              label: 'Voir mon reçu',
              subtitle: contribution!.codeRecu ?? 'Reçu de cotisation',
              onPressed: () => context.pushReplacement('/receipt/${contribution!.id}'),
            ),
          const SizedBox(height: 8),
          LinkButton(label: 'Retour', fontSize: 14, onPressed: () => context.pop()),
        ],
      ),
    );
  }
}

/// Coche de succès : le disque apparaît puis le trait se dessine.
class AnimatedCheck extends StatelessWidget {
  final double size;
  const AnimatedCheck({super.key, this.size = 96});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: 'Paiement réussi',
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: still ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 700),
        builder: (_, t, __) {
          final disc = Curves.easeOutBack.transform((t / 0.5).clamp(0.0, 1.0));
          final stroke = Curves.easeOutCubic.transform(((t - 0.35) / 0.65).clamp(0.0, 1.0));
          return Transform.scale(
            scale: disc,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(color: c.successSoft, shape: BoxShape.circle),
              child: CustomPaint(painter: _CheckPainter(progress: stroke, color: c.success)),
            ),
          );
        },
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  final double progress;
  final Color color;
  const _CheckPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final path = Path()
      ..moveTo(size.width * 0.30, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.66)
      ..lineTo(size.width * 0.71, size.height * 0.37);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.07
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CheckPainter old) => old.progress != progress || old.color != color;
}
