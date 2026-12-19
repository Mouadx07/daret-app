import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api_error.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../shared/amount_text.dart';
import '../../shared/app_card.dart';
import '../../shared/buttons.dart';
import '../../shared/icon_circle_button.dart';
import '../../shared/mini_dial.dart';
import '../../shared/section_header.dart';
import '../../shared/status.dart';
import '../../shared/widgets.dart';
import '../../shared/zellige_motif.dart';
import '../auth/auth_controller.dart';
import '../darets/darets_repository.dart';
import '../darets/models.dart';
import '../darets/pay_screen.dart';
import '../notifications/your_turn.dart';

final homeDaretsProvider = FutureProvider.autoDispose<List<Daret>>((ref) async {
  final p = await ref.watch(repoProvider).listDarets(size: 20);
  return p.items;
});

/// Ordre d'affichage sur l'accueil : en cours, puis ouvertes, puis le reste.
int _statusRank(String statut) => switch (statut) {
      'EN_COURS' => 0,
      'OUVERTE' => 1,
      'TERMINEE' => 2,
      _ => 3,
    };

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final dash = ref.watch(dashboardProvider);
    final darets = ref.watch(homeDaretsProvider);
    final notifications = ref.watch(notificationsProvider);
    final unread = notifications.valueOrNull?.where((n) => !n.lue).length ?? 0;
    final firstName = firstNameOf(user?.nom ?? '');
    final hour = DateTime.now().hour;
    final greeting = hour >= 5 && hour < 18 ? 'Bonjour,' : 'Bonsoir,';

    // "C'est votre tour" : à partir des notifications liées à une daret.
    ref.listen<AsyncValue<List<AppNotification>>>(notificationsProvider, (_, next) {
      final list = next.valueOrNull;
      if (list == null || user == null) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) maybeShowYourTurn(context, ref, list, user.nom);
      });
    });

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(dashboardProvider);
          ref.invalidate(homeDaretsProvider);
          ref.invalidate(notificationsProvider);
          await Future.wait([
            ref.read(dashboardProvider.future),
            ref.read(homeDaretsProvider.future),
          ]);
        },
        child: ListView(
          padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 16, bottom: 14),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          greeting,
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: context.colors.textMuted),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          firstName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.headlineMedium,
                        ),
                      ],
                    ),
                  ),
                  IconCircleButton(
                    icon: Icons.notifications_none_rounded,
                    tooltip: unread > 0 ? 'Notifications, $unread non lues' : 'Notifications',
                    size: 46,
                    badge: unread > 0,
                    onPressed: () => context.go('/notifications'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: dash.when(
                data: (d) => _NextDueHero(
                  due: d.prochaineEcheance,
                  score: d.score,
                  daret: darets.valueOrNull?.where((x) => x.id == d.prochaineEcheance?.daretId).firstOrNull,
                ),
                loading: () => const SkeletonBox(height: 232, radius: 28),
                error: (e, _) => AppCard(
                  radius: 28,
                  child: ErrorView(message: errorMessage(e), onRetry: () => ref.invalidate(dashboardProvider)),
                ),
              ),
            ),
            SectionHeader(
              title: 'Mes darets',
              actionLabel: 'Tout voir',
              onAction: () => context.push('/darets'),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AsyncView<List<Daret>>(
                value: darets,
                onRetry: () => ref.invalidate(homeDaretsProvider),
                loading: const Column(
                  children: [
                    SkeletonBox(height: 72, radius: 20),
                    SizedBox(height: 10),
                    SkeletonBox(height: 72, radius: 20),
                    SizedBox(height: 10),
                    SkeletonBox(height: 72, radius: 20),
                  ],
                ),
                data: (items) {
                  if (items.isEmpty) return const _EmptyDarets();
                  final sorted = [...items]..sort((a, b) => _statusRank(a.statut).compareTo(_statusRank(b.statut)));
                  return Column(
                    children: [
                      for (final (i, daret) in sorted.take(3).indexed) ...[
                        if (i > 0) const SizedBox(height: 10),
                        DaretRow(daret: daret),
                      ],
                    ],
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: ActionTile(
                      icon: Icons.add_rounded,
                      title: 'Créer',
                      subtitle: 'Lancez un cercle',
                      inverse: true,
                      onTap: () => context.push('/darets/new'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ActionTile(
                      icon: Icons.link_rounded,
                      title: 'Rejoindre',
                      subtitle: 'Avec un code',
                      onTap: () => context.push('/darets/join'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Carte hero "Prochaine cotisation" : montant, échéance en pastille safran,
/// bouton de paiement et accès aux reçus.
class _NextDueHero extends StatelessWidget {
  final NextDue? due;
  final double score;
  final Daret? daret;
  const _NextDueHero({required this.due, required this.score, required this.daret});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final soft = c.onMajorelle.withValues(alpha: 0.82);
    final due = this.due;

    if (due == null) {
      return HeroCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Prochaine cotisation', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: soft)),
            const SizedBox(height: 14),
            Text('Vous êtes à jour', style: context.text.headlineMedium!.copyWith(color: c.onMajorelle)),
            const SizedBox(height: 6),
            Text(
              'Aucune cotisation en attente pour le moment.',
              style: TextStyle(fontSize: 14, color: c.onMajorelle.withValues(alpha: 0.86)),
            ),
            const SizedBox(height: 18),
            OnMajorelleButton(label: "Voir l'historique", onPressed: () => context.push('/contributions')),
          ],
        ),
      );
    }

    final days = daysUntil(due.dateEcheance);
    final late = due.statut == 'EN_RETARD' || days < 0;
    final round = daret?.tourActuel;
    final line = [
      'Daret ${due.daretNom}',
      if (round != null) 'tour $round',
      formatDayMonth(due.dateEcheance),
    ].join(' · ');

    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  late ? 'Cotisation en retard' : 'Prochaine cotisation',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: soft),
                ),
              ),
              _DueChip(label: dueInLabel(days), late: late),
            ],
          ),
          const SizedBox(height: 14),
          AmountText.hero(due.montant, color: c.onMajorelle, currencyColor: soft),
          const SizedBox(height: 14),
          Text(
            line,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.onMajorelle.withValues(alpha: 0.86)),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OnMajorelleButton(
                  label: late ? 'Payer maintenant' : 'Payer ma cotisation',
                  onPressed: () => context.push(
                    '/pay',
                    extra: PayArgs(
                      cycleId: due.cycleId,
                      daretId: due.daretId,
                      daretNom: due.daretNom,
                      montant: due.montant,
                      dateEcheance: due.dateEcheance,
                      statut: due.statut,
                      currentScore: score,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              OnMajorelleIconButton(
                icon: Icons.receipt_long_outlined,
                tooltip: 'Voir mes reçus',
                onPressed: () => context.push('/contributions'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Pastille d'échéance : safran (information), rouge doux si la date est dépassée.
class _DueChip extends StatelessWidget {
  final String label;
  final bool late;
  const _DueChip({required this.label, required this.late});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: late ? c.dangerSoft : c.saffron,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          height: 1.2,
          color: late ? c.danger : c.onSaffron,
          fontFeatures: AppFonts.tabular,
        ),
      ),
    );
  }
}

/// Ligne de daret : mini-cadran, nom, montant et position, tour et statut.
class DaretRow extends StatelessWidget {
  final Daret daret;

  /// Par défaut : ouvre le détail de la daret.
  final VoidCallback? onTap;
  const DaretRow({super.key, required this.daret, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final d = daret;
    final open = d.statut == 'OUVERTE';
    final running = d.statut == 'EN_COURS';
    final subtitle = [
      formatMad(d.montant),
      if (open) '${d.membresInscrits}/${d.nombreMembres} inscrits' else periodiciteShort(d.periodicite),
      if (!open && d.maPosition != null) 'votre tour : ${d.maPosition}',
    ].join(' · ');

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      onTap: onTap ?? () => context.push('/darets/${d.id}'),
      child: Row(
        children: [
          open
              ? MiniDial.open(total: d.nombreMembres, registered: d.membresInscrits)
              : MiniDial(
                  total: d.nombreMembres,
                  currentRound: running ? d.tourActuel : (d.statut == 'TERMINEE' ? d.nombreMembres + 1 : null),
                  myPosition: d.maPosition,
                ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d.nom, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.titleMedium),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: c.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (running && d.tourActuel != null) ...[
                Text(
                  '${d.tourActuel}/${d.nombreMembres}',
                  style: TextStyle(
                    fontFamily: AppFonts.display,
                    fontFeatures: AppFonts.tabular,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                StatusPill.daret(d.statut, filled: false),
              ] else
                StatusPill.daret(d.statut),
            ],
          ),
        ],
      ),
    );
  }
}

/// Aucune daret : invitation à créer ou rejoindre (les tuiles suivent juste en dessous).
class _EmptyDarets extends StatelessWidget {
  const _EmptyDarets();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: c.primarySoft, shape: BoxShape.circle),
            child: Icon(Icons.groups_outlined, color: c.accentText, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Aucune daret pour l'instant", style: context.text.titleMedium),
                const SizedBox(height: 3),
                Text(
                  "Créez la vôtre ou rejoignez celle d'un proche avec son code.",
                  style: context.text.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
