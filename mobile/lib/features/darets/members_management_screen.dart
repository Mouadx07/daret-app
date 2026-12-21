import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../shared/app_card.dart';
import '../../shared/buttons.dart';
import '../../shared/score_ring.dart';
import '../../shared/screen_header.dart';
import '../../shared/status.dart';
import '../../shared/widgets.dart';
import 'darets_repository.dart';
import 'models.dart';

/// Gestion des membres : demandes à accepter ou refuser, retrait, suspension (F-12, F-14).
class MembersManagementScreen extends ConsumerStatefulWidget {
  final int daretId;
  const MembersManagementScreen({super.key, required this.daretId});

  @override
  ConsumerState<MembersManagementScreen> createState() => _MembersManagementScreenState();
}

class _MembersManagementScreenState extends ConsumerState<MembersManagementScreen> {
  int? _tab; // 0 : actifs, 1 : demandes ; choisi au premier chargement

  void _reload() {
    ref.invalidate(membersProvider(widget.daretId));
    ref.invalidate(daretProvider(widget.daretId));
  }

  Future<void> _act(Future<void> Function() action, String success) async {
    final ok = await runAction(context, action, success: success);
    if (ok) _reload();
  }

  Future<void> _remove(Member m) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Retirer ${m.nom} ?'),
        content: const Text('Sa place sera libérée et une notification lui sera envoyée. '
            'Le code d’invitation lui permettra de redemander à rejoindre.'),
        actions: [
          LinkButton(label: 'Retour', fontSize: 14, onPressed: () => c.pop(false)),
          LinkButton.danger(label: 'Retirer', onPressed: () => c.pop(true)),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    await _act(() => ref.read(repoProvider).removeMember(widget.daretId, m.membershipId), '${m.nom} retiré(e)');
  }

  @override
  Widget build(BuildContext context) {
    final daret = ref.watch(daretProvider(widget.daretId)).valueOrNull;
    final membersAsync = ref.watch(membersProvider(widget.daretId));
    final repo = ref.read(repoProvider);
    final top = MediaQuery.paddingOf(context).top + 16;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          _reload();
          await ref.read(membersProvider(widget.daretId).future);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16, top, 16, 24),
          children: [
            ScreenHeader(
              title: 'Membres',
              subtitle: daret == null ? null : '${daret.nom} · ${daret.membresInscrits} sur ${daret.nombreMembres}',
            ),
            const SizedBox(height: 16),
            AsyncView<List<Member>>(
              value: membersAsync,
              onRetry: _reload,
              loading: const Column(
                children: [
                  SkeletonBox(height: 44, radius: 22),
                  SizedBox(height: 14),
                  SkeletonBox(height: 120, radius: 20),
                ],
              ),
              data: (all) {
                final active = all.where((m) => m.statut == 'ACTIF' || m.statut == 'SUSPENDU').toList();
                final pending = all.where((m) => m.statut == 'EN_ATTENTE').toList();
                final tab = _tab ?? (pending.isNotEmpty ? 1 : 0);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedToggle(
                      labels: ['Actifs (${active.length})', 'Demandes (${pending.length})'],
                      index: tab,
                      onChanged: (i) => setState(() => _tab = i),
                    ),
                    const SizedBox(height: 14),
                    if (tab == 1) ...[
                      if (pending.isEmpty)
                        const EmptyState(
                          icon: Icons.mark_email_read_outlined,
                          title: 'Aucune demande',
                          message: "Les demandes d'adhésion apparaîtront ici.",
                        )
                      else
                        for (final (i, m) in pending.indexed) ...[
                          if (i > 0) const SizedBox(height: 10),
                          _RequestCard(
                            member: m,
                            onAccept: () => _act(
                              () => repo.setMemberStatus(widget.daretId, m.membershipId, 'ACTIF'),
                              '${m.nom} accepté(e)',
                            ),
                            onRefuse: () => _act(
                              () => repo.removeMember(widget.daretId, m.membershipId),
                              'Demande refusée',
                            ),
                          ),
                        ],
                    ] else ...[
                      if (active.isEmpty)
                        const EmptyState(icon: Icons.group_outlined, title: 'Aucun membre actif')
                      else
                        for (final (i, m) in active.indexed) ...[
                          if (i > 0) const SizedBox(height: 8),
                          _MemberRow(
                            member: m,
                            isOrganizer: daret != null && m.userId == daret.organisateurId,
                            onRemove: daret?.statut == 'OUVERTE' ? () => _remove(m) : null,
                            onToggle: () {
                              final next = m.statut == 'SUSPENDU' ? 'ACTIF' : 'SUSPENDU';
                              _act(
                                () => repo.setMemberStatus(widget.daretId, m.membershipId, next),
                                next == 'SUSPENDU' ? '${m.nom} suspendu(e)' : '${m.nom} réactivé(e)',
                              );
                            },
                          ),
                        ],
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Demande d'adhésion : identité, score, accepter ou refuser.
class _RequestCard extends StatelessWidget {
  final Member member;
  final VoidCallback onAccept;
  final VoidCallback onRefuse;
  const _RequestCard({required this.member, required this.onAccept, required this.onRefuse});

  @override
  Widget build(BuildContext context) {
    final level = scoreLevel(member.score);
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InitialsAvatar(name: member.nom, radius: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(member.nom, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.titleMedium),
                    const SizedBox(height: 2),
                    Text('Score de fiabilité ${member.score.toStringAsFixed(0)}/100', style: context.text.bodySmall),
                  ],
                ),
              ),
              StatusPill(label: level.label, tone: level.tone),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              CompactButton(label: 'Accepter', icon: Icons.check_rounded, onPressed: onAccept),
              const SizedBox(width: 6),
              LinkButton.danger(label: 'Refuser', onPressed: onRefuse),
            ],
          ),
        ],
      ),
    );
  }
}

/// Membre actif ou suspendu, avec l'action inverse (sauf pour l'organisateur).
/// Tant que la daret est ouverte, un membre actif peut être retiré.
class _MemberRow extends StatelessWidget {
  final Member member;
  final bool isOrganizer;
  final VoidCallback onToggle;
  final VoidCallback? onRemove;
  const _MemberRow({required this.member, required this.isOrganizer, required this.onToggle, this.onRemove});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final suspended = member.statut == 'SUSPENDU';
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      child: Row(
        children: [
          InitialsAvatar(
            name: member.nom,
            radius: 19,
            backgroundColor: suspended ? c.dangerSoft : c.primarySoft,
            textColor: suspended ? c.danger : c.primarySoftText,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(member.nom, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.titleSmall),
                const SizedBox(height: 2),
                Text(
                  [
                    'Score ${member.score.toStringAsFixed(0)}',
                    if (suspended) 'suspendu',
                    if (isOrganizer) 'organisateur',
                  ].join(' · '),
                  style: context.text.bodySmall!.copyWith(color: suspended ? c.danger : null),
                ),
              ],
            ),
          ),
          if (isOrganizer)
            const Padding(
              padding: EdgeInsets.only(right: 6),
              child: StatusPill(label: 'Organisateur', tone: PillTone.primary),
            )
          else if (suspended)
            LinkButton(label: 'Réactiver', onPressed: onToggle)
          else if (onRemove != null)
            LinkButton.danger(label: 'Retirer', fontSize: 13, onPressed: onRemove)
          else
            LinkButton.danger(label: 'Suspendre', fontSize: 13, onPressed: onToggle),
        ],
      ),
    );
  }
}
