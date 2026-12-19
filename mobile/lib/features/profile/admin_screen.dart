import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../shared/amount_text.dart';
import '../../shared/app_card.dart';
import '../../shared/buttons.dart';
import '../../shared/screen_header.dart';
import '../../shared/status.dart';
import '../../shared/widgets.dart';
import '../darets/darets_repository.dart';
import '../darets/models.dart';
import '../home/home_screen.dart';

final _adminStatsProvider = FutureProvider.autoDispose<AdminStats>((ref) => ref.watch(repoProvider).adminStats());
final _adminUsersProvider =
    FutureProvider.autoDispose<PageData<AdminUser>>((ref) => ref.watch(repoProvider).adminUsers());
final _adminDaretsProvider =
    FutureProvider.autoDispose<PageData<Daret>>((ref) => ref.watch(repoProvider).adminDarets());
final _adminReportsProvider =
    FutureProvider.autoDispose<PageData<SignalementItem>>((ref) => ref.watch(repoProvider).adminReports());

/// Espace administrateur : statistiques, comptes, darets et litiges (F-31 à F-33).
class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen> {
  int _tab = 0; // 0 : comptes, 1 : darets, 2 : litiges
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
    final openReports = ref.watch(_adminReportsProvider).valueOrNull?.items.where((r) => !r.resolu).length ?? 0;
    final top = MediaQuery.paddingOf(context).top + 16;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          _reload();
          await ref.read(_adminStatsProvider.future);
        },
        child: ListView(
          padding: EdgeInsets.fromLTRB(16, top, 16, 24),
          children: [
            const ScreenHeader(title: 'Administration', subtitle: 'Vue d’ensemble de la plateforme'),
            const SizedBox(height: 16),
            stats.when(
              data: (s) => _StatsGrid(stats: s),
              loading: () => const Column(
                children: [
                  Row(children: [
                    Expanded(child: SkeletonBox(height: 92, radius: 18)),
                    SizedBox(width: 10),
                    Expanded(child: SkeletonBox(height: 92, radius: 18)),
                  ]),
                  SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: SkeletonBox(height: 92, radius: 18)),
                    SizedBox(width: 10),
                    Expanded(child: SkeletonBox(height: 92, radius: 18)),
                  ]),
                ],
              ),
              error: (e, _) => ErrorView(message: 'Statistiques indisponibles.', onRetry: _reload),
            ),
            const SizedBox(height: 26),
            SegmentedToggle(
              labels: ['Comptes', 'Darets', openReports > 0 ? 'Litiges ($openReports)' : 'Litiges'],
              index: _tab,
              onChanged: (i) => setState(() => _tab = i),
            ),
            const SizedBox(height: 14),
            switch (_tab) {
              0 => _usersTab(),
              1 => _daretsTab(),
              _ => _reportsTab(),
            },
          ],
        ),
      ),
    );
  }

  Widget _usersTab() {
    final users = ref.watch(_adminUsersProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          decoration: const InputDecoration(
            hintText: 'Rechercher un nom ou un e-mail',
            prefixIcon: Icon(Icons.search_rounded, size: 20),
          ),
          onChanged: (v) => setState(() => _userQuery = v.trim().toLowerCase()),
        ),
        const SizedBox(height: 12),
        AsyncView<PageData<AdminUser>>(
          value: users,
          onRetry: _reload,
          loading: const _ListSkeleton(),
          data: (page) {
            final filtered = page.items
                .where((u) =>
                    _userQuery.isEmpty ||
                    u.nom.toLowerCase().contains(_userQuery) ||
                    u.email.toLowerCase().contains(_userQuery))
                .toList();
            if (filtered.isEmpty) {
              return const EmptyState(icon: Icons.person_search_outlined, title: 'Aucun compte trouvé');
            }
            return Column(
              children: [
                for (final (i, u) in filtered.indexed) ...[
                  if (i > 0) const SizedBox(height: 8),
                  _UserRow(
                    user: u,
                    onToggle: () async {
                      final next = u.statut == 'ACTIF' ? 'SUSPENDU' : 'ACTIF';
                      final ok = await runAction(
                        context,
                        () => ref.read(repoProvider).setAdminUserStatus(u.id, next),
                        success: next == 'SUSPENDU' ? 'Compte suspendu' : 'Compte réactivé',
                      );
                      if (ok) _reload();
                    },
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _daretsTab() => AsyncView<PageData<Daret>>(
        value: ref.watch(_adminDaretsProvider),
        onRetry: _reload,
        loading: const _ListSkeleton(),
        data: (page) => page.items.isEmpty
            ? const EmptyState(icon: Icons.groups_outlined, title: 'Aucune daret')
            : Column(
                children: [
                  for (final (i, d) in page.items.indexed) ...[
                    if (i > 0) const SizedBox(height: 10),
                    DaretRow(daret: d),
                  ],
                ],
              ),
      );

  Widget _reportsTab() => AsyncView<PageData<SignalementItem>>(
        value: ref.watch(_adminReportsProvider),
        onRetry: _reload,
        loading: const _ListSkeleton(),
        data: (page) => page.items.isEmpty
            ? const EmptyState(
                icon: Icons.verified_outlined,
                title: 'Aucun litige',
                message: 'Les signalements des membres apparaîtront ici.',
              )
            : Column(
                children: [
                  for (final (i, r) in page.items.indexed) ...[
                    if (i > 0) const SizedBox(height: 10),
                    _ReportCard(
                      report: r,
                      onResolve: () async {
                        final ok = await runAction(
                          context,
                          () => ref.read(repoProvider).resolveReport(r.id),
                          success: 'Litige classé',
                        );
                        if (ok) _reload();
                      },
                    ),
                  ],
                ],
              ),
      );
}

class _StatsGrid extends StatelessWidget {
  final AdminStats stats;
  const _StatsGrid({required this.stats});

  @override
  Widget build(BuildContext context) {
    final s = stats;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: StatTile.number(
                label: 'Utilisateurs',
                value: s.utilisateurs,
                caption: '${s.utilisateursSuspendus} suspendu${s.utilisateursSuspendus > 1 ? 's' : ''}',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatTile.number(
                  label: 'Darets en cours', value: s.daretsEnCours, caption: 'sur ${s.darets} au total'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        StatTile(
          label: 'Volume des cotisations',
          value: AmountText(s.volumeCotisationsSimulees, size: 24),
          caption: 'paiements simulés, sans argent réel',
        ),
      ],
    );
  }
}

class _UserRow extends StatelessWidget {
  final AdminUser user;
  final VoidCallback onToggle;
  const _UserRow({required this.user, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final suspended = user.statut != 'ACTIF';
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      child: Row(
        children: [
          InitialsAvatar(
            name: user.nom,
            radius: 19,
            backgroundColor: suspended ? c.dangerSoft : c.primarySoft,
            textColor: suspended ? c.danger : c.primarySoftText,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.nom, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.titleSmall),
                const SizedBox(height: 2),
                Text(
                  '${user.email} · score ${user.score.toStringAsFixed(0)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall,
                ),
              ],
            ),
          ),
          if (user.role == 'ADMIN')
            const Padding(
              padding: EdgeInsets.only(right: 6),
              child: StatusPill(label: 'Admin', tone: PillTone.primary),
            )
          else if (suspended)
            LinkButton(label: 'Réactiver', onPressed: onToggle)
          else
            LinkButton.danger(label: 'Suspendre', fontSize: 13, onPressed: onToggle),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final SignalementItem report;
  final VoidCallback onResolve;
  const _ReportCard({required this.report, required this.onResolve});

  @override
  Widget build(BuildContext context) {
    final r = report;
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ToneIcon(r.resolu ? Icons.check_rounded : Icons.flag_outlined,
                  tone: r.resolu ? PillTone.success : PillTone.danger),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.daretNom, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.titleMedium),
                    const SizedBox(height: 2),
                    Text('${r.auteurNom} · ${formatDayMonth(r.dateCreation)}', style: context.text.bodySmall),
                  ],
                ),
              ),
              StatusPill(label: r.resolu ? 'Classé' : 'Ouvert', tone: r.resolu ? PillTone.success : PillTone.danger),
            ],
          ),
          const SizedBox(height: 12),
          Text(r.motif, style: context.text.bodyMedium),
          if (!r.resolu) ...[
            const SizedBox(height: 14),
            CompactButton(label: 'Classer le litige', icon: Icons.check_rounded, onPressed: onResolve),
          ],
        ],
      ),
    );
  }
}

class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton();

  @override
  Widget build(BuildContext context) => const Column(
        children: [
          SkeletonBox(height: 68, radius: 20),
          SizedBox(height: 8),
          SkeletonBox(height: 68, radius: 20),
          SizedBox(height: 8),
          SkeletonBox(height: 68, radius: 20),
        ],
      );
}
