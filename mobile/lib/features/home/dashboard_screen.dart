import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../shared/widgets.dart';
import '../../shared/zellige_header.dart';
import '../darets/darets_repository.dart';
import '../darets/models.dart';

/// Écran 9 : Tableau de bord avec anneau de score, courbe et répartition (F-28, F-29, F-30).
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dash = ref.watch(dashboardProvider);
    final contribs = ref.watch(contributionsProvider);

    return Scaffold(
      body: SafeArea(
        child: AsyncView<Dashboard>(
          value: dash,
          onRetry: () {
            ref.invalidate(dashboardProvider);
            ref.invalidate(contributionsProvider);
          },
          data: (d) => RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(dashboardProvider);
              ref.invalidate(contributionsProvider);
              await ref.read(dashboardProvider.future);
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              children: [
                Text(
                  tr(context, 'Tableau de bord', 'لوحة القيادة'),
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                // Anneau de score de fiabilité
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 82,
                          height: 82,
                          child: CustomPaint(
                            painter: RingGaugePainter(
                              progress: d.score / 100,
                              activeColor: d.score >= 80
                                  ? kPrimary
                                  : d.score >= 50
                                      ? kSaffron
                                      : kDanger,
                              strokeWidth: 9,
                            ),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    d.score.toStringAsFixed(0),
                                    style: const TextStyle(
                                        fontSize: 22, fontWeight: FontWeight.w800, color: kPrimary),
                                  ),
                                  const Text('/ 100', style: TextStyle(fontSize: 10, color: kTextMuted)),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Score de fiabilité',
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: kTextPrimary)),
                              const SizedBox(height: 4),
                              Text(
                                d.score >= 80
                                    ? 'Aucun retard de plus de 3 jours'
                                    : 'Des retards ont impacté votre score',
                                style: const TextStyle(fontSize: 12, color: kTextMuted),
                              ),
                              const SizedBox(height: 8),
                              StatusChip(
                                label: d.score >= 80
                                    ? 'Très fiable'
                                    : d.score >= 50
                                        ? 'Moyen'
                                        : 'À surveiller',
                                color: d.score >= 80
                                    ? kEmerald
                                    : d.score >= 50
                                        ? kSaffron
                                        : kDanger,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Total cotisé', style: TextStyle(fontSize: 12, color: kTextMuted)),
                              const SizedBox(height: 6),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  formatMad(d.totalCotise),
                                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kTextPrimary),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text('${d.daretsActives} darets actives',
                                  style: const TextStyle(fontSize: 11, color: kTextMuted)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Prochain tour', style: TextStyle(fontSize: 12, color: kTextMuted)),
                              const SizedBox(height: 6),
                              Text(
                                d.prochaineEcheance?.daretNom ?? 'À jour',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: kTextPrimary),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                d.prochaineEcheance != null
                                    ? formatDate(d.prochaineEcheance!.dateEcheance)
                                    : '${d.cotisationsEnAttente} en attente',
                                style: const TextStyle(fontSize: 11, color: kTextMuted),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                _ContributionsCurveCard(contribs: contribs),
                const SizedBox(height: 6),
                _OnTimeDonutCard(contribs: contribs),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => context.push('/contributions'),
                  icon: const Icon(Icons.receipt_long_outlined),
                  label: const Text('Historique des cotisations'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => context.push('/receipt/verify'),
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Vérifier un reçu'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContributionsCurveCard extends StatelessWidget {
  final AsyncValue<PageData<ContributionItem>> contribs;
  const _ContributionsCurveCard({required this.contribs});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Cotisations par tour (MAD)', style: TextStyle(fontSize: 13, color: kTextMuted)),
            const SizedBox(height: 12),
            contribs.when(
              data: (page) {
                final items = page.items.take(8).toList().reversed.toList();
                if (items.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text('Aucune cotisation enregistrée.', style: TextStyle(color: kTextMuted)),
                  );
                }
                return SizedBox(
                  height: 76,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: SparklinePainter(
                      values: items.map((e) => e.montant).toList(),
                      color: kPrimary,
                    ),
                  ),
                );
              },
              loading: () => const SizedBox(height: 76, child: Center(child: CircularProgressIndicator())),
              error: (_, __) => const Text('Impossible de charger.', style: TextStyle(color: kTextMuted)),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnTimeDonutCard extends StatelessWidget {
  final AsyncValue<PageData<ContributionItem>> contribs;
  const _OnTimeDonutCard({required this.contribs});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: contribs.when(
          data: (page) {
            final total = page.items.length;
            final paid = page.items.where((c) => c.statut == 'PAYE').length;
            final late = page.items.where((c) => c.statut == 'EN_RETARD').length;
            final paidPct = total == 0 ? 100 : ((paid / total) * 100).round();
            final latePct = total == 0 ? 0 : ((late / total) * 100).round();
            return Row(
              children: [
                SizedBox(
                  width: 58,
                  height: 58,
                  child: CustomPaint(
                    painter: RingGaugePainter(
                      progress: total == 0 ? 1.0 : paid / total,
                      activeColor: kEmerald,
                      trackColor: kSaffron,
                      strokeWidth: 9,
                    ),
                  ),
                ),
                const SizedBox(width: 18),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('$paidPct % ', style: const TextStyle(fontWeight: FontWeight.w800, color: kEmerald)),
                        const Text('payé à temps', style: TextStyle(fontSize: 13, color: kTextPrimary)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text('$latePct % ', style: const TextStyle(fontWeight: FontWeight.w800, color: kSaffronText)),
                        const Text('en retard', style: TextStyle(fontSize: 13, color: kTextPrimary)),
                      ],
                    ),
                  ],
                ),
              ],
            );
          },
          loading: () => const SizedBox(height: 58, child: Center(child: CircularProgressIndicator())),
          error: (_, __) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}
