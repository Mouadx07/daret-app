import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../shared/amount_text.dart';
import '../../shared/app_card.dart';
import '../../shared/buttons.dart';
import '../../shared/score_ring.dart';
import '../../shared/screen_header.dart';
import '../../shared/section_header.dart';
import '../../shared/status.dart';
import '../../shared/widgets.dart';
import '../darets/darets_repository.dart';
import '../darets/models.dart';

/// Cotisations payées, pour le graphique mensuel.
final _paidContributionsProvider = FutureProvider.autoDispose<List<ContributionItem>>(
  (ref) async => (await ref.watch(repoProvider).myContributions(statut: 'PAYE', size: 100)).items,
);

/// Total payé par mois sur les `months` derniers mois (le mois en cours en dernier).
List<({DateTime month, double total})> monthlyTotals(List<ContributionItem> paid, {int months = 6, DateTime? now}) {
  final n = now ?? DateTime.now();
  final buckets = [for (var i = months - 1; i >= 0; i--) DateTime(n.year, n.month - i)];
  return [
    for (final m in buckets)
      (
        month: m,
        total: paid.where((c) {
          final d = c.datePaiement ?? c.dateEcheance;
          return d.year == m.year && d.month == m.month;
        }).fold(0.0, (sum, c) => sum + c.montant),
      ),
  ];
}

/// Tableau de bord : score de fiabilité, totaux et cotisations par mois (F-28 à F-30).
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dash = ref.watch(dashboardProvider);
    final paid = ref.watch(_paidContributionsProvider);
    final top = MediaQuery.paddingOf(context).top + 16;

    void reload() {
      ref.invalidate(dashboardProvider);
      ref.invalidate(_paidContributionsProvider);
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          reload();
          await ref.read(dashboardProvider.future);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16, top, 16, 24),
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 4),
              child: PageTitle(title: 'Tableau de bord', caption: 'Votre activité'),
            ),
            const SizedBox(height: 18),
            AsyncView<Dashboard>(
              value: dash,
              onRetry: reload,
              loading: const Column(
                children: [
                  SkeletonBox(height: 132, radius: 20),
                  SizedBox(height: 10),
                  SkeletonBox(height: 180, radius: 18),
                ],
              ),
              data: (d) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ScoreCard(score: d.score),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: StatTile(
                          label: 'Total cotisé',
                          value: AmountText(d.totalCotise, size: 22),
                          caption: 'depuis le début',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StatTile.number(
                          label: 'Darets actives',
                          value: d.daretsActives,
                          caption: 'en cours',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: StatTile.number(
                          label: 'En attente',
                          value: d.cotisationsEnAttente,
                          caption: d.cotisationsEnAttente > 1 ? 'cotisations à payer' : 'cotisation à payer',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StatTile(
                          label: 'Prochaine échéance',
                          value: Text(
                            d.prochaineEcheance == null ? 'À jour' : formatDayMonth(d.prochaineEcheance!.dateEcheance),
                            style: context.text.headlineSmall!.copyWith(fontSize: 22),
                          ),
                          caption: d.prochaineEcheance?.daretNom ?? 'rien à payer',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SectionHeader(
              title: 'Cotisations par mois',
              padding: EdgeInsets.fromLTRB(4, 26, 4, 10),
            ),
            AppCard(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              child: paid.when(
                data: (items) => _MonthlyChart(data: monthlyTotals(items)),
                loading: () => const SkeletonBox(height: 190, radius: 14),
                error: (_, __) => SizedBox(
                  height: 120,
                  child: Center(child: Text('Graphique indisponible pour le moment.', style: context.text.bodySmall)),
                ),
              ),
            ),
            const SizedBox(height: 26),
            Row(
              children: [
                Expanded(
                  child: ActionTile(
                    icon: Icons.receipt_long_outlined,
                    title: 'Historique',
                    subtitle: 'Mes cotisations',
                    inverse: true,
                    onTap: () => context.push('/contributions'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ActionTile(
                    icon: Icons.qr_code_scanner_rounded,
                    title: 'Vérifier',
                    subtitle: 'Un reçu',
                    onTap: () => context.push('/receipt/verify'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  final double score;
  const _ScoreCard({required this.score});

  @override
  Widget build(BuildContext context) {
    final level = scoreLevel(score);
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          ScoreRing(score: score),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Score de fiabilité', style: context.text.titleMedium),
                const SizedBox(height: 4),
                Text(
                  score >= 80
                      ? 'Aucun retard de plus de 3 jours ne pèse sur votre score.'
                      : 'Chaque retard de plus de 3 jours retire 5 points.',
                  style: context.text.bodySmall,
                ),
                const SizedBox(height: 10),
                StatusPill(label: level.label, tone: level.tone),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Barres des montants payés par mois. Le mois en cours est en `progress` plein,
/// les précédents en version atténuée.
class _MonthlyChart extends StatelessWidget {
  final List<({DateTime month, double total})> data;
  const _MonthlyChart({required this.data});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final total = data.fold(0.0, (s, e) => s + e.total);
    final maxValue = data.map((e) => e.total).fold(0.0, math.max);
    final maxY = maxValue <= 0 ? 100.0 : maxValue * 1.2;
    final axis = TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: c.textMuted);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: Text('Payé sur 6 mois', style: context.text.bodySmall)),
            AmountText(total, size: 17),
          ],
        ),
        const SizedBox(height: 14),
        Semantics(
          label: data.map((e) => '${formatMonthShort(e.month)} ${formatMad(e.total)}').join(', '),
          excludeSemantics: true,
          child: SizedBox(
            height: 170,
            child: BarChart(
              duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 450),
              BarChartData(
                maxY: maxY,
                alignment: BarChartAlignment.spaceAround,
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  drawVerticalLine: false,
                  horizontalInterval: maxY / 4,
                  getDrawingHorizontalLine: (_) => FlLine(color: c.divider, strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  topTitles: const AxisTitles(),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 26,
                      getTitlesWidget: (value, meta) {
                        final i = value.toInt();
                        if (i < 0 || i >= data.length) return const SizedBox.shrink();
                        return SideTitleWidget(meta: meta, child: Text(formatMonthShort(data[i].month), style: axis));
                      },
                    ),
                  ),
                ),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => c.inverse,
                    tooltipBorderRadius: BorderRadius.circular(10),
                    getTooltipItem: (group, _, rod, __) => BarTooltipItem(
                      formatMad(rod.toY),
                      TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w700, color: c.onInverse, fontFamily: AppFonts.body),
                    ),
                  ),
                ),
                barGroups: [
                  for (final (i, e) in data.indexed)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: e.total,
                          width: 22,
                          color: i == data.length - 1 ? c.progress : c.progress.withValues(alpha: 0.45),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
