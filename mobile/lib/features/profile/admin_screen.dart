import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../shared/widgets.dart';
import '../../shared/zellige_header.dart';
import '../darets/darets_repository.dart';
import '../darets/models.dart';

final _adminStatsProvider = FutureProvider.autoDispose<AdminStats>((ref) => ref.watch(repoProvider).adminStats());
final _adminUsersProvider = FutureProvider.autoDispose<PageData<AdminUser>>((ref) => ref.watch(repoProvider).adminUsers());
final _adminDaretsProvider = FutureProvider.autoDispose<PageData<Daret>>((ref) => ref.watch(repoProvider).adminDarets());
final _adminReportsProvider =
    FutureProvider.autoDispose<PageData<SignalementItem>>((ref) => ref.watch(repoProvider).adminReports());

/// Écrans 12 & 19 : Espace administrateur (F-31 à F-33).
class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen> {
  int _tab = 0; // 0: Comptes, 1: Darets, 2: Litiges
  String _userQuery = '';

  void _reload() {
    ref.invalidate(_adminStatsProvider);
    ref.invalidate(_adminUsersProvider);
    ref.invalidate(_adminDaretsProvider);
    ref.invalidate(_adminReportsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final stats = ref.watch(_adminStatsProvider);
    final users = ref.watch(_adminUsersProvider);
    final darets = ref.watch(_adminDaretsProvider);
    final reports = ref.watch(_adminReportsProvider);

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          ZelligeHeader(
            padding: const EdgeInsets.fromLTRB(12, 12, 20, 24),
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => context.pop(),
                      icon: Icon(Icons.arrow_back, color: context.colors.onMajorelle),
                    ),
                    Text(
                      'Administration',
                      style: TextStyle(color: context.colors.onMajorelle, fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                stats.when(
                  data: (s) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      children: [
                        Expanded(child: _HeaderMetric('Utilisateurs', '${s.utilisateurs}')),
                        Expanded(child: _HeaderMetric('Darets actives', '${s.daretsEnCours}')),
                        Expanded(
                          child: _HeaderMetric(
                            'Volume simulé',
                            s.volumeCotisationsSimulees >= 1000
                                ? '${(s.volumeCotisationsSimulees / 1000).toStringAsFixed(0)} k'
                                : s.volumeCotisationsSimulees.toStringAsFixed(0),
                          ),
                        ),
                      ],
                    ),
                  ),
                  loading: () => Center(child: CircularProgressIndicator(color: context.colors.onMajorelle)),
                  error: (_, __) => const SizedBox.shrink(),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                SegmentedToggle(
                  labels: const ['Comptes', 'Darets', 'Litiges'],
                  index: _tab,
                  onChanged: (i) => setState(() => _tab = i),
                ),
                const SizedBox(height: 14),
                if (_tab == 0) ...[
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Rechercher un utilisateur',
                      prefixIcon: Icon(Icons.search, color: context.colors.textMuted),
                    ),
                    onChanged: (v) => setState(() => _userQuery = v.trim().toLowerCase()),
                  ),
                  const SizedBox(height: 12),
                  AsyncView<PageData<AdminUser>>(
                    value: users,
                    onRetry: _reload,
                    data: (page) {
                      final filtered = page.items
                          .where((u) =>
                              _userQuery.isEmpty ||
                              u.nom.toLowerCase().contains(_userQuery) ||
                              u.email.toLowerCase().contains(_userQuery))
                          .toList();
                      return Column(
                        children: [
                          for (final u in filtered)
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        InitialsAvatar(
                                          name: u.nom,
                                          radius: 18,
                                          backgroundColor: u.statut == 'ACTIF' ? context.colors.successSoft : context.colors.dangerSoft,
                                          textColor: u.statut == 'ACTIF' ? context.colors.success : context.colors.danger,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(u.nom, style: const TextStyle(fontWeight: FontWeight.w700)),
                                              Text(u.email, style: TextStyle(fontSize: 12, color: context.colors.textMuted)),
                                            ],
                                          ),
                                        ),
                                        StatusChip(
                                          label: u.statut == 'ACTIF' ? 'Actif' : 'Suspendu',
                                          color: statusColor(context, u.statut),
                                        ),
                                      ],
                                    ),
                                    if (u.role != 'ADMIN') ...[
                                      const SizedBox(height: 10),
                                      OutlinedButton(
                                        onPressed: () async {
                                          final next = u.statut == 'ACTIF' ? 'SUSPENDU' : 'ACTIF';
                                          final ok = await runAction(
                                            context,
                                            () => ref.read(repoProvider).setAdminUserStatus(u.id, next),
                                          );
                                          if (ok) _reload();
                                        },
                                        child: Text(u.statut == 'ACTIF' ? 'Suspendre le compte' : 'Réactiver le compte'),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ] else if (_tab == 1)
                  AsyncView<PageData<Daret>>(
                    value: darets,
                    onRetry: _reload,
                    data: (page) => Column(
                      children: [
                        for (final d in page.items)
                          Card(
                            child: ListTile(
                              title: Text(d.nom, style: const TextStyle(fontWeight: FontWeight.w700)),
                              subtitle: Text('${d.membresInscrits}/${d.nombreMembres} membres · ${formatMad(d.montant)}'),
                              trailing: StatusChip(label: daretStatutLabel(d.statut), color: statusColor(context, d.statut)),
                              onTap: () => context.push('/darets/${d.id}'),
                            ),
                          ),
                      ],
                    ),
                  )
                else
                  AsyncView<AdminStats>(
                    value: stats,
                    onRetry: _reload,
                    data: (s) => Column(
                      children: [
                        reports.when(
                          data: (rPage) => Column(
                            children: [
                              if (rPage.items.isEmpty)
                                Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Text('Aucun litige signalé.', style: TextStyle(color: context.colors.textMuted)),
                                  ),
                                )
                              else
                                for (final rep in rPage.items)
                                  Card(
                                    child: Padding(
                                      padding: const EdgeInsets.all(14),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(rep.daretNom,
                                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                                              ),
                                              StatusChip(
                                                label: rep.resolu ? 'Classé' : 'Litige ouvert',
                                                color: rep.resolu ? context.colors.success : context.colors.danger,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text('Signalé par ${rep.auteurNom} : ${rep.motif}',
                                              style: TextStyle(fontSize: 12, color: context.colors.textMuted)),
                                          if (!rep.resolu) ...[
                                            const SizedBox(height: 10),
                                            FilledButton(
                                              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(38)),
                                              onPressed: () async {
                                                final ok = await runAction(
                                                  context,
                                                  () => ref.read(repoProvider).resolveReport(rep.id),
                                                  success: 'Litige classé',
                                                );
                                                if (ok) _reload();
                                              },
                                              child: const Text('Classer'),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                              const SizedBox(height: 8),
                            ],
                          ),
                          loading: () => const SizedBox.shrink(),
                          error: (_, __) => const SizedBox.shrink(),
                        ),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Statistiques globales',
                                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                                const SizedBox(height: 10),
                                _StatRow('Total utilisateurs', '${s.utilisateurs}'),
                                _StatRow('Utilisateurs suspendus', '${s.utilisateursSuspendus}'),
                                _StatRow('Total darets', '${s.darets}'),
                                _StatRow('Darets en cours', '${s.daretsEnCours}'),
                                _StatRow('Volume cotisations', formatMad(s.volumeCotisationsSimulees)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Darets actives', style: TextStyle(fontSize: 13, color: context.colors.textMuted)),
                                const SizedBox(height: 12),
                                SizedBox(
                                  height: 70,
                                  width: double.infinity,
                                  child: CustomPaint(
                                    painter: SparklinePainter(
                                      values: [
                                        1,
                                        (s.daretsEnCours * 0.6).clamp(1, 100).toDouble(),
                                        (s.daretsEnCours * 0.8).clamp(1, 100).toDouble(),
                                        s.daretsEnCours.toDouble().clamp(1, 100),
                                      ],
                                      color: context.colors.accentText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderMetric extends StatelessWidget {
  final String label;
  final String value;
  const _HeaderMetric(this.label, this.value);

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: context.colors.onMajorelle.withValues(alpha: 0.8), fontSize: 11)),
          const SizedBox(height: 2),
          Text(value, style: TextStyle(color: context.colors.onMajorelle, fontSize: 22, fontWeight: FontWeight.w800)),
        ],
      );
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  const _StatRow(this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(child: Text(label, style: TextStyle(color: context.colors.textMuted))),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      );
}
