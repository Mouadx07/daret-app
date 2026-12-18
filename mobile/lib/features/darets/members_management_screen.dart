import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../shared/status.dart';
import '../../shared/widgets.dart';
import 'darets_repository.dart';
import 'models.dart';

/// Écran 15 : Gestion des membres — Demandes à accepter/refuser et suspension (F-12, F-14).
class MembersManagementScreen extends ConsumerStatefulWidget {
  final int daretId;
  const MembersManagementScreen({super.key, required this.daretId});

  @override
  ConsumerState<MembersManagementScreen> createState() => _MembersManagementScreenState();
}

class _MembersManagementScreenState extends ConsumerState<MembersManagementScreen> {
  int _tab = 1; // 0: Actifs, 1: Demandes

  void _reload() {
    ref.invalidate(membersProvider(widget.daretId));
    ref.invalidate(daretProvider(widget.daretId));
  }

  @override
  Widget build(BuildContext context) {
    final daretAsync = ref.watch(daretProvider(widget.daretId));
    final membersAsync = ref.watch(membersProvider(widget.daretId));
    final daret = daretAsync.valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Membres', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            if (daret != null)
              Text(
                '${daret.nom} · ${daret.membresInscrits} sur ${daret.nombreMembres}',
                style: TextStyle(fontSize: 12, color: context.colors.textMuted, fontWeight: FontWeight.w500),
              ),
          ],
        ),
      ),
      body: AsyncView<List<Member>>(
        value: membersAsync,
        onRetry: _reload,
        data: (all) {
          final active = all.where((m) => m.statut == 'ACTIF' || m.statut == 'SUSPENDU').toList();
          final pending = all.where((m) => m.statut == 'EN_ATTENTE').toList();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              SegmentedToggle(
                labels: ['Actifs (${active.length})', 'Demandes (${pending.length})'],
                index: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
              const SizedBox(height: 16),
              if (_tab == 1) ...[
                if (pending.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text("Aucune demande d'adhésion en attente.", style: TextStyle(color: context.colors.textMuted)),
                    ),
                  )
                else
                  for (final m in pending)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                InitialsAvatar(name: m.nom, radius: 20, backgroundColor: context.colors.successSoft, textColor: context.colors.success),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(m.nom, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                                      Text('Score ${m.score.toStringAsFixed(0)} / 100',
                                          style: TextStyle(fontSize: 12, color: context.colors.textMuted)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton(
                                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(42)),
                                    onPressed: () async {
                                      final ok = await runAction(
                                        context,
                                        () => ref.read(repoProvider).setMemberStatus(widget.daretId, m.membershipId, 'ACTIF'),
                                        success: '${m.nom} accepté(e)',
                                      );
                                      if (ok) _reload();
                                    },
                                    child: const Text('Accepter'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size.fromHeight(42),
                                      foregroundColor: context.colors.danger,
                                      side: BorderSide(color: context.colors.danger),
                                    ),
                                    onPressed: () async {
                                      final ok = await runAction(
                                        context,
                                        () => ref.read(repoProvider).removeMember(widget.daretId, m.membershipId),
                                        success: 'Demande refusée',
                                      );
                                      if (ok) _reload();
                                    },
                                    child: const Text('Refuser'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
              ] else ...[
                for (final m in active)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          InitialsAvatar(
                            name: m.nom,
                            radius: 18,
                            backgroundColor: m.statut == 'SUSPENDU' ? context.colors.dangerSoft : context.colors.saffronSoft,
                            textColor: m.statut == 'SUSPENDU' ? context.colors.danger : context.colors.saffronSoftText,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(m.nom, style: const TextStyle(fontWeight: FontWeight.w700)),
                                Text('Score ${m.score.toStringAsFixed(0)}',
                                    style: TextStyle(fontSize: 12, color: context.colors.textMuted)),
                              ],
                            ),
                          ),
                          if (daret != null && m.userId != daret.organisateurId)
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(100, 36),
                                foregroundColor: m.statut == 'SUSPENDU' ? context.colors.accentText : context.colors.danger,
                                side: BorderSide(color: m.statut == 'SUSPENDU' ? context.colors.accentText : context.colors.danger),
                              ),
                              onPressed: () async {
                                final next = m.statut == 'SUSPENDU' ? 'ACTIF' : 'SUSPENDU';
                                final ok = await runAction(
                                  context,
                                  () => ref.read(repoProvider).setMemberStatus(widget.daretId, m.membershipId, next),
                                  success: next == 'SUSPENDU' ? '${m.nom} suspendu(e)' : '${m.nom} réactivé(e)',
                                );
                                if (ok) _reload();
                              },
                              child: Text(
                                m.statut == 'SUSPENDU' ? 'Réactiver' : 'Suspendre',
                                style: const TextStyle(fontSize: 12),
                              ),
                            )
                          else
                            const StatusPill(label: 'Organisateur', tone: PillTone.primary),
                        ],
                      ),
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}
