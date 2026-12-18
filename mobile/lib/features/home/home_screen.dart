import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api_error.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../shared/widgets.dart';
import '../../shared/zellige_header.dart';
import '../auth/auth_controller.dart';
import '../darets/darets_repository.dart';
import '../darets/models.dart';
import '../darets/pay_screen.dart';

final homeDaretsProvider = FutureProvider.autoDispose<List<Daret>>((ref) async {
  final p = await ref.watch(repoProvider).listDarets(size: 20);
  return p.items;
});

final _shownTurnNotifIds = <int>{};

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final dash = ref.watch(dashboardProvider);
    final darets = ref.watch(homeDaretsProvider);
    final firstName = user?.nom.split(' ').first ?? '';

    ref.listen<AsyncValue<List<AppNotification>>>(notificationsProvider, (_, next) {
      final list = next.valueOrNull;
      if (list == null || !context.mounted) return;
      final turn = list.where((n) => !n.lue && n.type == 'VOTRE_TOUR' && !_shownTurnNotifIds.contains(n.id)).firstOrNull;
      if (turn != null) {
        _shownTurnNotifIds.add(turn.id);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!context.mounted) return;
          final firstDaret = darets.valueOrNull?.firstOrNull;
          showYourTurnDialog(
            context,
            firstName: firstName,
            daretName: firstDaret?.nom ?? 'Daret',
            cycleNumero: 1,
            cagnotte: firstDaret?.cagnotte ?? 0,
            membersCount: firstDaret?.nombreMembres ?? 0,
            paidCount: firstDaret?.membresInscrits ?? 0,
            onViewDetail: () {
              ref.read(repoProvider).markRead(turn.id);
              ref.invalidate(notificationsProvider);
              if (firstDaret != null) context.push('/darets/${firstDaret.id}');
            },
          );
        });
      }
    });
    // Déclenche le chargement des notifications pour détecter "C'est votre tour"
    ref.watch(notificationsProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(dashboardProvider);
          ref.invalidate(homeDaretsProvider);
          await Future.wait([
            ref.read(dashboardProvider.future),
            ref.read(homeDaretsProvider.future),
          ]);
        },
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // En-tête zellige bleu Majorelle
            ZelligeHeader(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 48),
              child: Row(
                children: [
                  InitialsAvatar(
                    name: user?.nom ?? 'D',
                    radius: 22,
                    backgroundColor: context.colors.saffron,
                    textColor: context.colors.onSaffron,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bonjour $firstName',
                          style: TextStyle(color: context.colors.onMajorelle, fontSize: 19, fontWeight: FontWeight.w800),
                        ),
                        dash.when(
                          data: (d) => Text(
                            '${d.daretsActives} daret${d.daretsActives > 1 ? 's' : ''} en cours',
                            style: TextStyle(color: context.colors.onMajorelle.withValues(alpha: 0.85), fontSize: 12),
                          ),
                          loading: () => Text('Chargement...',
                              style: TextStyle(color: context.colors.onMajorelle.withValues(alpha: 0.85), fontSize: 12)),
                          error: (_, __) => const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => context.go('/notifications'),
                    icon: Icon(Icons.notifications_outlined, color: context.colors.onMajorelle),
                  ),
                ],
              ),
            ),

            // Carte prochaine échéance chevauchante
            Transform.translate(
              offset: const Offset(0, -28),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    dash.when(
                      data: (d) => _NextDueHighlightCard(due: d.prochaineEcheance, score: d.score),
                      loading: () => const Card(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SkeletonBox(height: 16, width: 120),
                              SizedBox(height: 10),
                              SkeletonBox(height: 28, width: 160),
                              SizedBox(height: 14),
                              SkeletonBox(height: 46),
                            ],
                          ),
                        ),
                      ),
                      error: (e, _) => Card(
                        child: ErrorView(
                          message: errorMessage(e),
                          onRetry: () => ref.invalidate(dashboardProvider),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Text('Mes darets',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => context.push('/darets'),
                          child: Text('Tout voir',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: context.colors.accentText)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    AsyncView<List<Daret>>(
                      value: darets,
                      onRetry: () => ref.invalidate(homeDaretsProvider),
                      loading: const Column(
                        children: [
                          SkeletonBox(height: 92),
                          SizedBox(height: 10),
                          SkeletonBox(height: 92),
                        ],
                      ),
                      data: (items) {
                        if (items.isEmpty) {
                          return _EmptyHomeState();
                        }
                        return Column(
                          children: [
                            for (final daret in items.take(5)) _DaretSummaryCard(daret: daret),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: () => context.push('/darets/new'),
                              child: const Text('+ Créer une daret'),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () => context.push('/darets/join'),
                              child: Text('Rejoindre avec un code',
                                  style: TextStyle(color: context.colors.accentText, fontWeight: FontWeight.w600)),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NextDueHighlightCard extends StatelessWidget {
  final NextDue? due;
  final double score;
  const _NextDueHighlightCard({required this.due, required this.score});

  @override
  Widget build(BuildContext context) {
    if (due == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: context.colors.successSoft, shape: BoxShape.circle),
                child: Icon(Icons.check, color: context.colors.success, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Aucune cotisation en attente', style: TextStyle(fontWeight: FontWeight.w700)),
                    Text('Vous êtes à jour sur vos tours.', style: TextStyle(fontSize: 12, color: context.colors.textMuted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final isLate = due!.statut == 'EN_RETARD';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  formatMad(due!.montant),
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: context.colors.textPrimary),
                ),
                const Spacer(),
                StatusChip(
                  label: paymentStatutLabel(due!.statut),
                  color: isLate ? context.colors.danger : context.colors.saffron,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${due!.daretNom} · le ${formatDate(due!.dateEcheance)}',
              style: TextStyle(fontSize: 13, color: context.colors.textMuted),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () => context.push(
                '/pay',
                extra: PayArgs(
                  cycleId: due!.cycleId,
                  daretId: due!.daretId,
                  daretNom: due!.daretNom,
                  montant: due!.montant,
                  dateEcheance: due!.dateEcheance,
                  statut: due!.statut,
                  currentScore: score,
                ),
              ),
              child: Text(isLate ? 'Payer maintenant' : 'Payer ma cotisation'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DaretSummaryCard extends StatelessWidget {
  final Daret daret;
  const _DaretSummaryCard({required this.daret});

  @override
  Widget build(BuildContext context) {
    final extra = daret.membresInscrits > 3 ? daret.membresInscrits - 3 : 0;
    return Card(
      child: InkWell(
        onTap: () => context.push('/darets/${daret.id}'),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      daret.nom,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: context.colors.textPrimary),
                    ),
                  ),
                  StatusChip(label: daretStatutLabel(daret.statut), color: statusColor(context, daret.statut)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  // Avatars empilés des membres
                  _MiniAvatar('A', context.colors.primarySoft, context.colors.accentText),
                  const SizedBox(width: 4),
                  if (daret.membresInscrits >= 2) ...[
                    _MiniAvatar('S', context.colors.saffronSoft, context.colors.saffronSoftText),
                    const SizedBox(width: 4),
                  ],
                  if (daret.membresInscrits >= 3) ...[
                    _MiniAvatar('Y', context.colors.successSoft, context.colors.success),
                    const SizedBox(width: 4),
                  ],
                  if (extra > 0) _MiniAvatar('+$extra', context.colors.track, context.colors.textMuted),
                  const Spacer(),
                  Text(
                    '${periodiciteLabel(daret.periodicite)} · ${daret.membresInscrits}/${daret.nombreMembres}',
                    style: TextStyle(fontSize: 12, color: context.colors.textMuted),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniAvatar extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;
  const _MiniAvatar(this.text, this.bg, this.fg);

  @override
  Widget build(BuildContext context) => Container(
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        child: Text(text, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: fg)),
      );
}

/// État vide (Écran 21)
class _EmptyHomeState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(color: context.colors.primarySoft, shape: BoxShape.circle),
            child: Icon(Icons.group_outlined, color: context.colors.accentText, size: 30),
          ),
          const SizedBox(height: 16),
          Text(
            "Aucune daret pour l'instant",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: context.colors.textPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            "Créez la vôtre ou rejoignez celle d'un proche avec son code.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: context.colors.textMuted),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => context.push('/darets/new'),
            child: const Text('+ Créer une daret'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () => context.push('/darets/join'),
            child: const Text("Saisir un code d'invitation"),
          ),
        ],
      ),
    );
  }
}
