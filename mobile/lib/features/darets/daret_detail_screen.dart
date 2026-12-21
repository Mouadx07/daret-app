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
import '../../shared/daret_dial.dart';
import '../../shared/icon_circle_button.dart';
import '../../shared/screen_header.dart';
import '../../shared/segment_bar.dart';
import '../../shared/status.dart';
import '../../shared/widgets.dart';
import '../../shared/zellige_motif.dart';
import '../auth/auth_controller.dart';
import '../home/home_screen.dart';
import 'darets_repository.dart';
import 'models.dart';
import 'pay_screen.dart';

class DaretDetailScreen extends ConsumerStatefulWidget {
  final int id;
  const DaretDetailScreen({super.key, required this.id});

  @override
  ConsumerState<DaretDetailScreen> createState() => _DaretDetailScreenState();
}

class _DaretDetailScreenState extends ConsumerState<DaretDetailScreen> {
  int _tab = 0; // 0 : Membres, 1 : Tours, 2 : Cotisations

  void _reload() {
    ref.invalidate(daretProvider(widget.id));
    ref.invalidate(membersProvider(widget.id));
    ref.invalidate(cyclesProvider(widget.id));
    ref.invalidate(dashboardProvider);
    ref.invalidate(homeDaretsProvider);
    ref.invalidate(contributionsProvider);
  }

  void _back() => context.canPop() ? context.pop() : context.go('/');

  Future<void> _reportDialog(int daretId) async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Signaler un litige'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Décrivez le problème (ex. retard non justifié)...'),
        ),
        actions: [
          TextButton(onPressed: () => c.pop(false), child: const Text('Annuler')),
          FilledButton(onPressed: () => c.pop(true), child: const Text('Envoyer')),
        ],
      ),
    );
    if (ok == true && ctrl.text.trim().isNotEmpty && mounted) {
      await runAction(
        context,
        () => ref.read(repoProvider).createReport(daretId, ctrl.text),
        success: 'Signalement envoyé à l’administrateur',
      );
    }
    ctrl.dispose();
  }

  Future<void> _closeCycle(CycleItem cycle) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Clôturer le tour ${cycle.numero} ?'),
        content: const Text('Le tour suivant commencera aussitôt. Toutes les cotisations doivent avoir été reçues.'),
        actions: [
          TextButton(onPressed: () => c.pop(false), child: const Text('Annuler')),
          FilledButton(onPressed: () => c.pop(true), child: const Text('Clôturer')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final done = await runAction(
      context,
      () => ref.read(repoProvider).closeCycle(cycle.id),
      success: 'Tour clôturé',
    );
    if (done) _reload();
  }

  /// Annule la demande d'adhésion ou quitte la daret (tant qu'elle est ouverte).
  Future<void> _leave(Daret d) async {
    final pending = d.demandeEnAttente;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(pending ? 'Annuler votre demande ?' : 'Quitter « ${d.nom} » ?'),
        content: Text(pending
            ? '${d.organisateurNom} sera prévenu(e). Vous pourrez la renvoyer avec le code d’invitation.'
            : 'Votre place sera libérée et ${d.organisateurNom} sera prévenu(e). '
                'Vous pourrez revenir avec le code tant que la daret est ouverte.'),
        actions: [
          LinkButton(label: 'Retour', fontSize: 14, onPressed: () => c.pop(false)),
          LinkButton.danger(label: pending ? 'Annuler la demande' : 'Quitter', onPressed: () => c.pop(true)),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    final ok = await runAction(
      context,
      () => ref.read(repoProvider).leave(d.id),
      success: pending ? 'Demande annulée' : 'Vous avez quitté la daret',
    );
    if (ok && mounted) {
      ref.invalidate(homeDaretsProvider);
      ref.invalidate(dashboardProvider);
      context.go('/');
    }
  }

  /// Actions de l'organisateur et signalement, regroupées dans une feuille.
  Future<void> _showMore(Daret d, {required bool isOrganizer, required CycleItem? activeCycle, required int pending}) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) {
        void go(VoidCallback action) {
          Navigator.of(sheet).pop();
          action();
        }

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isOrganizer) ...[
                  _SheetAction(
                    icon: Icons.manage_accounts_outlined,
                    label: pending > 0
                        ? 'Gérer les membres ($pending demande${pending > 1 ? 's' : ''})'
                        : 'Gérer les membres',
                    onTap: () => go(() async {
                      await context.push('/darets/${d.id}/members');
                      _reload();
                    }),
                  ),
                  if (d.statut == 'OUVERTE') ...[
                    _SheetAction(
                      icon: Icons.shuffle_rounded,
                      label: 'Fixer l’ordre de passage',
                      onTap: () => go(() => context.push('/darets/${d.id}/order')),
                    ),
                    _SheetAction(
                      icon: Icons.edit_outlined,
                      label: 'Modifier ou annuler la daret',
                      onTap: () => go(() => context.push('/darets/${d.id}/edit')),
                    ),
                  ],
                  if (activeCycle != null)
                    _SheetAction(
                      icon: Icons.task_alt_rounded,
                      label: 'Clôturer le tour ${activeCycle.numero}',
                      onTap: () => go(() => _closeCycle(activeCycle)),
                    ),
                ],
                if (!isOrganizer && d.statut == 'OUVERTE' && d.monStatut != null)
                  _SheetAction(
                    icon: d.demandeEnAttente ? Icons.close_rounded : Icons.logout_rounded,
                    label: d.demandeEnAttente ? 'Annuler ma demande' : 'Quitter la daret',
                    danger: true,
                    onTap: () => go(() => _leave(d)),
                  ),
                _SheetAction(
                  icon: Icons.flag_outlined,
                  label: 'Signaler un litige',
                  danger: true,
                  onTap: () => go(() => _reportDialog(d.id)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final daretAsync = ref.watch(daretProvider(widget.id));
    final cycles = ref.watch(cyclesProvider(widget.id)).valueOrNull;
    final members = ref.watch(membersProvider(widget.id)).valueOrNull;
    final contributions = ref.watch(contributionsProvider).valueOrNull;
    final me = ref.watch(authControllerProvider).user;
    final daret = daretAsync.valueOrNull;
    final isOrganizer = daret != null && me != null && daret.organisateurId == me.id;

    final activeCycle = cycles?.where((c) => c.statut == 'EN_COURS').firstOrNull;
    final pendingMembers = members?.where((m) => m.statut == 'EN_ATTENTE').length ?? 0;
    final top = MediaQuery.paddingOf(context).top + 16;

    return Scaffold(
      body: AsyncView<Daret>(
        value: daretAsync,
        onRetry: _reload,
        errorHeader: ScreenHeader(title: 'Daret', onBack: _back),
        loading: Padding(
          padding: EdgeInsets.fromLTRB(16, top, 16, 0),
          child: const Column(
            children: [
              SkeletonBox(height: 44, radius: 22),
              SizedBox(height: 24),
              SkeletonBox(height: 300, width: 300, radius: 150),
              SizedBox(height: 18),
              SkeletonBox(height: 64, radius: 18),
            ],
          ),
        ),
        data: (d) {
          if (d.statut == 'TERMINEE') {
            return _CompletedDaretView(daret: d, me: me, onBack: _back);
          }

          final myPending = me == null ? null : activeCycle?.enAttente.where((p) => p.userId == me.id).firstOrNull;
          final myContribution = activeCycle == null
              ? null
              : contributions?.items.where((c) => c.cycleId == activeCycle.id && c.statut == 'PAYE').firstOrNull;

          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    _reload();
                    await ref.read(daretProvider(widget.id).future);
                  },
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(16, top, 16, 16),
                    children: [
                      _Header(
                        title: d.nom,
                        onBack: _back,
                        onShare: d.demandeEnAttente ? null : () => context.push('/darets/share/${d.id}'),
                        onMore: () => _showMore(d,
                            isOrganizer: isOrganizer, activeCycle: activeCycle, pending: pendingMembers),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _Chip('${formatMad(d.montant)} / ${periodiciteUnit(d.periodicite)}'),
                          _Chip('${d.nombreMembres} membres'),
                          _Chip.status(d.statut),
                        ],
                      ),
                      if (d.statut == 'EN_COURS') ...[
                        const SizedBox(height: 18),
                        _Dial(daret: d, members: members, cycle: activeCycle, meId: me?.id),
                        if (d.maPosition != null) ...[
                          const SizedBox(height: 18),
                          _YourTurnCard(daret: d, cycles: cycles),
                        ],
                        if (activeCycle != null) ...[
                          const SizedBox(height: 12),
                          _CollectCard(cycle: activeCycle, meId: me?.id),
                        ],
                      ] else if (d.statut == 'OUVERTE' && d.demandeEnAttente) ...[
                        const SizedBox(height: 18),
                        _PendingRequestCard(daret: d, onCancel: () => _leave(d)),
                      ] else if (d.statut == 'OUVERTE') ...[
                        const SizedBox(height: 18),
                        _InvitationCard(daret: d),
                      ] else ...[
                        const SizedBox(height: 18),
                        AppCard.info(
                          child: Text('Cette daret a été annulée.', style: context.text.bodyMedium),
                        ),
                      ],
                      if (!d.demandeEnAttente) ...[
                        const SizedBox(height: 26),
                        SegmentedToggle(
                          labels: const ['Membres', 'Tours', 'Cotisations'],
                          index: _tab,
                          onChanged: (i) => setState(() => _tab = i),
                        ),
                        const SizedBox(height: 14),
                        if (_tab == 0)
                          _MembersTab(daret: d, isOrganizer: isOrganizer, meId: me?.id, onChanged: _reload)
                        else if (_tab == 1)
                          _CyclesTab(daret: d, meName: me?.nom)
                        else
                          _ContributionsTab(daretId: d.id, currentRound: d.tourActuel),
                      ],
                    ],
                  ),
                ),
              ),
              _StickyCta(
                daret: d,
                isOrganizer: isOrganizer,
                activeCycle: activeCycle,
                myPending: myPending,
                myContribution: myContribution,
                score: me?.score ?? 100,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String title;
  final VoidCallback onBack;
  final VoidCallback? onShare;
  final VoidCallback onMore;
  const _Header({required this.title, required this.onBack, this.onShare, required this.onMore});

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
          const SizedBox(width: 10),
          if (onShare != null) ...[
            IconCircleButton(icon: Icons.ios_share_rounded, tooltip: 'Partager le code', onPressed: onShare),
            const SizedBox(width: 8),
          ],
          IconCircleButton(icon: Icons.more_horiz_rounded, tooltip: "Plus d'actions", onPressed: onMore),
        ],
      );
}

/// Pastille d'information (montant, membres) ou de statut.
class _Chip extends StatelessWidget {
  final String label;
  final PillTone? tone;
  const _Chip(this.label) : tone = null;

  _Chip.status(String code)
      : label = statusInfo(StatusDomain.daret, code).label,
        tone = statusInfo(StatusDomain.daret, code).tone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg) = tone == null ? (c.surface, c.textPrimary) : toneColors(c, tone!);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: tone == null ? Border.all(color: c.border) : null,
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, height: 1.2, color: fg, fontFeatures: AppFonts.tabular),
      ),
    );
  }
}

class _Dial extends StatelessWidget {
  final Daret daret;
  final List<Member>? members;
  final CycleItem? cycle;
  final int? meId;
  const _Dial({required this.daret, required this.members, required this.cycle, required this.meId});

  @override
  Widget build(BuildContext context) {
    final list = members;
    if (list == null) {
      return const Center(child: SkeletonBox(height: DaretDial.size, width: DaretDial.size, radius: DaretDial.size / 2));
    }
    final ordered = list.where((m) => m.ordrePassage != null).toList()
      ..sort((a, b) => a.ordrePassage!.compareTo(b.ordrePassage!));
    return Center(
      child: DaretDial(
        members: [for (final m in ordered) DialMember(name: m.nom, isMe: m.userId == meId)],
        currentRound: daret.tourActuel,
        beneficiaryName: cycle == null ? null : firstNameOf(cycle!.beneficiaireNom),
        amount: cycle?.cagnotte ?? daret.cagnotte,
      ),
    );
  }
}

/// Carte "Votre tour" : étoile zellige safran, numéro et date de passage.
class _YourTurnCard extends StatelessWidget {
  final Daret daret;
  final List<CycleItem>? cycles;
  const _YourTurnCard({required this.daret, required this.cycles});

  @override
  Widget build(BuildContext context) {
    final pos = daret.maPosition!;
    final current = daret.tourActuel ?? 0;
    final mine = cycles?.where((c) => c.numero == pos).firstOrNull;
    final amount = formatMad(mine?.cagnotte ?? daret.cagnotte);
    final date = mine == null ? '' : ' · ${formatLongDate(mine.dateEcheance)}';
    final (String title, String subtitle) = switch (pos.compareTo(current)) {
      > 0 => ('Votre tour : n°$pos$date', 'Vous recevrez $amount'),
      0 => ("C'est votre tour : n°$pos", 'Vous recevez $amount ce tour-ci'),
      _ => ('Votre tour : n°$pos$date', 'Vous avez reçu $amount'),
    };
    return AppCard.info(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          const ZelligeStar(size: 34),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(subtitle, style: context.text.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Collecte du tour en cours : compteur, barre segmentée et membres qui doivent encore payer.
class _CollectCard extends StatelessWidget {
  final CycleItem cycle;
  final int? meId;
  const _CollectCard({required this.cycle, required this.meId});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final pending = cycle.enAttente;
    final mePending = pending.any((p) => p.userId == meId);
    final others = pending.where((p) => p.userId != meId).map((p) => shortNameOf(p.nom)).toList();
    const shown = 3;
    final names = [
      if (mePending) 'vous',
      ...others.take(shown),
      if (others.length > shown) '${others.length - shown} autre${others.length - shown > 1 ? 's' : ''}',
    ];
    final late = pending.any((p) => p.statut == 'EN_RETARD');
    final footer = pending.isEmpty
        ? 'Toutes les cotisations sont reçues.'
        : 'En attente : ${names.join(', ')} · échéance ${formatDayMonth(cycle.dateEcheance)}';

    return AppCard.info(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text('Collecte du tour ${cycle.numero}',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
              ),
              Text.rich(
                TextSpan(children: [
                  TextSpan(text: '${cycle.payees} '),
                  TextSpan(
                    text: '/ ${cycle.total} ont payé',
                    style: TextStyle(fontFamily: AppFonts.body, color: c.textMuted, fontWeight: FontWeight.w600),
                  ),
                ]),
                style: TextStyle(
                  fontFamily: AppFonts.display,
                  fontFeatures: AppFonts.tabular,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SegmentBar(total: cycle.total, filled: cycle.payees),
          const SizedBox(height: 12),
          Text(
            footer,
            style: context.text.bodySmall!.copyWith(color: late ? c.danger : null),
          ),
        ],
      ),
    );
  }
}

/// Demande d'adhésion envoyée : en attente de l'organisateur.
class _PendingRequestCard extends StatelessWidget {
  final Daret daret;
  final VoidCallback onCancel;
  const _PendingRequestCard({required this.daret, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard.info(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: c.saffronSoft, shape: BoxShape.circle),
            child: Icon(Icons.hourglass_top_rounded, size: 20, color: c.saffronSoftText),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Demande en attente de validation',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(
                  '${daret.organisateurNom} doit accepter votre demande. '
                  'Les membres et les tours seront visibles ensuite.',
                  style: context.text.bodySmall,
                ),
                const SizedBox(height: 4),
                Transform.translate(
                  offset: const Offset(-8, 0),
                  child: LinkButton.danger(label: 'Annuler ma demande', fontSize: 13, onPressed: onCancel),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Daret ouverte : code d'invitation et remplissage.
class _InvitationCard extends StatelessWidget {
  final Daret daret;
  const _InvitationCard({required this.daret});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final d = daret;
    final left = math.max(0, d.nombreMembres - d.membresInscrits);
    return AppCard.info(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("CODE D'INVITATION", style: context.text.labelSmall),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: SelectableText(
                  d.codeInvitation,
                  style: context.text.headlineMedium!.copyWith(letterSpacing: 3, color: c.accentText),
                ),
              ),
              IconCircleButton(
                icon: Icons.copy_rounded,
                tooltip: 'Copier le code',
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: d.codeInvitation));
                  showSnack(context, 'Code copié : ${d.codeInvitation}');
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(child: Text('Inscriptions', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800))),
              Text(
                '${d.membresInscrits} / ${d.nombreMembres}',
                style: TextStyle(
                  fontFamily: AppFonts.display,
                  fontFeatures: AppFonts.tabular,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SegmentBar(total: d.nombreMembres, filled: d.membresInscrits),
          const SizedBox(height: 12),
          Text(
            left == 0
                ? 'Daret complète : l’ordre de passage peut être fixé.'
                : '$left place${left > 1 ? 's' : ''} libre${left > 1 ? 's' : ''} · début le ${formatLongDate(d.dateDebut)}',
            style: context.text.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Action principale fixée en bas de l'écran.
class _StickyCta extends StatelessWidget {
  final Daret daret;
  final bool isOrganizer;
  final CycleItem? activeCycle;
  final PendingPayer? myPending;
  final ContributionItem? myContribution;
  final double score;

  const _StickyCta({
    required this.daret,
    required this.isOrganizer,
    required this.activeCycle,
    required this.myPending,
    required this.myContribution,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    final d = daret;
    final cycle = activeCycle;
    Widget? button;

    if (d.demandeEnAttente) {
      button = null;
    } else if (d.statut == 'EN_COURS' && cycle != null && myPending != null) {
      final days = daysUntil(cycle.dateEcheance);
      final late = myPending!.statut == 'EN_RETARD' || days < 0;
      button = ActionButton(
        label: late ? 'Payer maintenant' : 'Payer ma cotisation',
        subtitle: late
            ? 'Tour ${cycle.numero} · ${dueInLabel(days)}'
            : 'Tour ${cycle.numero} · avant le ${formatDayMonth(cycle.dateEcheance)}',
        amount: d.montant,
        onPressed: () => context.push(
          '/pay',
          extra: PayArgs(
            cycleId: cycle.id,
            daretId: d.id,
            daretNom: d.nom,
            montant: d.montant,
            dateEcheance: cycle.dateEcheance,
            statut: myPending!.statut,
            currentScore: score,
          ),
        ),
      );
    } else if (d.statut == 'EN_COURS' && cycle != null && myContribution != null) {
      button = ActionButton(
        label: 'Voir mon reçu',
        subtitle: 'Tour ${cycle.numero} · cotisation payée',
        onPressed: () => context.push('/receipt/${myContribution!.id}'),
      );
    } else if (d.statut == 'OUVERTE' && isOrganizer && d.membresInscrits >= d.nombreMembres) {
      button = ActionButton(
        label: 'Fixer l’ordre de passage',
        subtitle: 'Tirage au sort ou ordre manuel',
        onPressed: () => context.push('/darets/${d.id}/order'),
      );
    } else if (d.statut == 'OUVERTE') {
      final left = math.max(0, d.nombreMembres - d.membresInscrits);
      button = ActionButton(
        label: 'Inviter des membres',
        subtitle: '$left place${left > 1 ? 's' : ''} à pourvoir',
        onPressed: () => context.push('/darets/share/${d.id}'),
      );
    }

    if (button == null) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, math.max(MediaQuery.paddingOf(context).bottom, 16)),
      child: button,
    );
  }
}

class _SheetAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;
  const _SheetAction({required this.icon, required this.label, required this.onTap, this.danger = false});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: danger ? c.dangerSoft : c.primarySoft, shape: BoxShape.circle),
              child: Icon(icon, size: 20, color: danger ? c.danger : c.accentText),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: danger ? c.danger : c.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Daret terminée : bilan du cycle.
class _CompletedDaretView extends StatelessWidget {
  final Daret daret;
  final UserModel? me;
  final VoidCallback onBack;
  const _CompletedDaretView({required this.daret, required this.me, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final soft = c.onMajorelle.withValues(alpha: 0.86);
    final total = daret.montant * daret.nombreMembres;
    return ListView(
      padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 16, 16, 24),
      children: [
        Row(
          children: [
            IconCircleButton(icon: Icons.chevron_left_rounded, iconSize: 24, tooltip: 'Retour', onPressed: onBack),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                daret.nom,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleLarge!.copyWith(fontSize: 21),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        HeroCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ZelligeStar(size: 40, holeColor: c.majorelle),
              const SizedBox(height: 14),
              Text('Cycle terminé', style: context.text.headlineMedium!.copyWith(color: c.onMajorelle)),
              const SizedBox(height: 6),
              Text(
                '${daret.nombreMembres} tours clôturés · ${formatMad(daret.montant)} / ${periodiciteUnit(daret.periodicite)}',
                style: TextStyle(fontSize: 14, color: soft),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _StatCard(label: 'Versé', amount: total)),
            const SizedBox(width: 10),
            Expanded(child: _StatCard(label: 'Reçu', amount: daret.cagnotte)),
          ],
        ),
        const SizedBox(height: 12),
        AppCard.info(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  "Chacun a reçu exactement ce qu'il a versé, sans intérêt ni frais.",
                  style: context.text.bodySmall,
                ),
              ),
              const SizedBox(width: 12),
              StatusPill(label: 'Score ${(me?.score ?? 100).toStringAsFixed(0)}/100', tone: PillTone.success),
            ],
          ),
        ),
        const SizedBox(height: 26),
        ActionButton(
          label: 'Relancer une daret',
          subtitle: 'Avec les mêmes réglages ou de nouveaux',
          onPressed: () => context.push('/darets/new'),
        ),
        const SizedBox(height: 8),
        Center(child: LinkButton(label: "Voir l'historique", onPressed: () => context.push('/contributions'))),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final double amount;
  const _StatCard({required this.label, required this.amount});

  @override
  Widget build(BuildContext context) => AppCard.info(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: context.text.bodySmall),
            const SizedBox(height: 4),
            AmountText(amount, size: 20),
          ],
        ),
      );
}

class _MembersTab extends ConsumerWidget {
  final Daret daret;
  final bool isOrganizer;
  final int? meId;
  final VoidCallback onChanged;
  const _MembersTab({required this.daret, required this.isOrganizer, required this.meId, required this.onChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final async = ref.watch(membersProvider(daret.id));
    return AsyncView<List<Member>>(
      value: async,
      onRetry: () => ref.invalidate(membersProvider(daret.id)),
      loading: const Column(children: [SkeletonBox(height: 64, radius: 20), SizedBox(height: 8), SkeletonBox(height: 64, radius: 20)]),
      data: (list) {
        final sorted = [...list]..sort((a, b) => (a.ordrePassage ?? 999).compareTo(b.ordrePassage ?? 999));
        return Column(
          children: [
            for (final (i, m) in sorted.indexed) ...[
              if (i > 0) const SizedBox(height: 8),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: m.userId == meId ? c.surface : c.primarySoft,
                        shape: BoxShape.circle,
                        border: m.userId == meId ? Border.all(color: c.accentText, width: 2) : null,
                      ),
                      child: Text(
                        m.ordrePassage != null ? '${m.ordrePassage}' : initialsOf(m.nom),
                        style: TextStyle(
                          fontFamily: AppFonts.display,
                          fontFeatures: AppFonts.tabular,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: m.userId == meId ? c.accentText : c.primarySoftText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.userId == meId ? '${m.nom} (vous)' : m.nom,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            [
                              'Score ${m.score.toStringAsFixed(0)}',
                              if (m.userId == daret.organisateurId) 'organisateur',
                            ].join(' · '),
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (isOrganizer && daret.statut == 'OUVERTE' && m.statut == 'EN_ATTENTE')
                      LinkButton(
                        label: 'Accepter',
                        onPressed: () async {
                          final ok = await runAction(
                            context,
                            () => ref.read(repoProvider).setMemberStatus(daret.id, m.membershipId, 'ACTIF'),
                          );
                          if (ok) onChanged();
                        },
                      )
                    else
                      StatusPill.membre(m.statut),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Calendrier des tours : n°, bénéficiaire, date, statut.
class _CyclesTab extends ConsumerWidget {
  final Daret daret;
  final String? meName;
  const _CyclesTab({required this.daret, required this.meName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    if (daret.statut == 'OUVERTE') {
      return AppCard.info(
        child: Text('Les tours seront générés une fois l’ordre de passage fixé.', style: context.text.bodySmall),
      );
    }
    final async = ref.watch(cyclesProvider(daret.id));
    final micro = context.text.labelSmall!.copyWith(fontSize: 10.5, letterSpacing: 1);
    return AsyncView<List<CycleItem>>(
      value: async,
      onRetry: () => ref.invalidate(cyclesProvider(daret.id)),
      loading: const SkeletonBox(height: 240, radius: 20),
      data: (list) => AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Row(
                children: [
                  SizedBox(width: 34, child: Text('N°', style: micro)),
                  Expanded(child: Text('BÉNÉFICIAIRE', style: micro)),
                  SizedBox(width: 74, child: Text('DATE', style: micro)),
                  SizedBox(width: 76, child: Text('STATUT', style: micro, textAlign: TextAlign.right)),
                ],
              ),
            ),
            for (final cy in list) ...[
              Divider(height: 1, thickness: 1, color: c.divider),
              MergeSemantics(
                child: Container(
                  color: cy.statut == 'EN_COURS' ? c.primarySoft.withValues(alpha: 0.45) : null,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 34,
                        child: Text(
                          '${cy.numero}',
                          style: TextStyle(
                            fontFamily: AppFonts.display,
                            fontFeatures: AppFonts.tabular,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: cy.statut == 'A_VENIR' ? c.textMuted : c.textPrimary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          cy.beneficiaireNom == meName ? 'Vous' : shortNameOf(cy.beneficiaireNom),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: cy.beneficiaireNom == meName ? FontWeight.w800 : FontWeight.w600,
                            color: cy.beneficiaireNom == meName ? c.accentText : c.textPrimary,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 74,
                        child: Text(
                          _shortDate(cy.dateEcheance),
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: c.textMuted, fontFeatures: AppFonts.tabular),
                        ),
                      ),
                      SizedBox(
                        width: 76,
                        child: Align(alignment: Alignment.centerRight, child: StatusPill.cycle(cy.statut)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _shortDate(DateTime d) =>
      d.year == DateTime.now().year ? formatDayMonth(d) : '${formatDayMonth(d)} ${d.year % 100}';
}

class _ContributionsTab extends ConsumerWidget {
  final int daretId;
  final int? currentRound;
  const _ContributionsTab({required this.daretId, required this.currentRound});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(contributionsProvider);
    return AsyncView<PageData<ContributionItem>>(
      value: async,
      onRetry: () => ref.invalidate(contributionsProvider),
      loading: const SkeletonBox(height: 64, radius: 20),
      data: (page) {
        // Les cotisations des tours à venir existent déjà côté serveur : on ne montre que les tours commencés.
        final items = page.items
            .where((c) => c.daretId == daretId && (currentRound == null || c.cycleNumero <= currentRound!))
            .toList();
        if (items.isEmpty) {
          return AppCard.info(child: Text('Aucune cotisation pour cette daret.', style: context.text.bodySmall));
        }
        return Column(
          children: [
            for (final (i, c) in items.indexed) ...[
              if (i > 0) const SizedBox(height: 8),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                onTap: c.statut == 'PAYE' ? () => context.push('/receipt/${c.id}') : null,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tour ${c.cycleNumero}', style: context.text.titleSmall),
                          const SizedBox(height: 2),
                          Text(
                            c.codeRecu ?? 'Échéance ${formatDayMonth(c.dateEcheance)}',
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        AmountText(c.montant, size: 15),
                        const SizedBox(height: 3),
                        StatusPill.paiement(c.statut),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
