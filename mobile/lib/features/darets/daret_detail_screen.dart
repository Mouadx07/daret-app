import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../shared/widgets.dart';
import '../../shared/zellige_header.dart';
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
  int _tab = 1; // 0: Membres, 1: Tours, 2: Cotisations

  void _reload() {
    ref.invalidate(daretProvider(widget.id));
    ref.invalidate(membersProvider(widget.id));
    ref.invalidate(cyclesProvider(widget.id));
    ref.invalidate(dashboardProvider);
    ref.invalidate(homeDaretsProvider);
    ref.invalidate(contributionsProvider);
  }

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

  @override
  Widget build(BuildContext context) {
    final daretAsync = ref.watch(daretProvider(widget.id));
    final cyclesAsync = ref.watch(cyclesProvider(widget.id));
    final membersAsync = ref.watch(membersProvider(widget.id));
    final me = ref.watch(authControllerProvider).user;
    final daret = daretAsync.valueOrNull;
    final isOrganizer = daret != null && me != null && daret.organisateurId == me.id;

    final activeCycle = cyclesAsync.valueOrNull?.where((c) => c.statut == 'EN_COURS').firstOrNull;
    final pendingMembers = membersAsync.valueOrNull?.where((m) => m.statut == 'EN_ATTENTE').length ?? 0;

    return Scaffold(
      body: AsyncView<Daret>(
        value: daretAsync,
        onRetry: _reload,
        data: (d) {
          // Écran 18 : Daret terminée (F-19, RG-05, RG-10)
          if (d.statut == 'TERMINEE') {
            return _CompletedDaretView(daret: d, me: me, onBack: () => context.pop());
          }

          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    _reload();
                    await ref.read(daretProvider(widget.id).future);
                  },
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      ZelligeHeader(
                        padding: const EdgeInsets.fromLTRB(12, 12, 16, 26),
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
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        d.nom,
                                        style: TextStyle(
                                            color: context.colors.onMajorelle, fontSize: 19, fontWeight: FontWeight.w800),
                                      ),
                                      Text(
                                        '${periodiciteLabel(d.periodicite)} · ${d.membresInscrits}/${d.nombreMembres} membres',
                                        style: TextStyle(color: context.colors.onMajorelle.withValues(alpha: 0.85), fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isOrganizer && d.statut == 'OUVERTE')
                                  IconButton(
                                    tooltip: 'Modifier ou annuler',
                                    onPressed: () => context.push('/darets/${d.id}/edit'),
                                    icon: Icon(Icons.edit_outlined, color: context.colors.onMajorelle),
                                  ),
                                IconButton(
                                  tooltip: 'Signaler un litige',
                                  onPressed: () => _reportDialog(d.id),
                                  icon: Icon(Icons.flag_outlined, color: context.colors.onMajorelle),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    activeCycle != null ? 'Cagnotte du tour ${activeCycle.numero}' : 'Cagnotte par tour',
                                    style: TextStyle(color: context.colors.onMajorelle.withValues(alpha: 0.85), fontSize: 12),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    formatMad(d.cagnotte),
                                    style: TextStyle(
                                        color: context.colors.onMajorelle, fontSize: 30, fontWeight: FontWeight.w800),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (d.statut == 'OUVERTE') ...[
                              Card(
                                child: ListTile(
                                  title: Text("Code d'invitation", style: TextStyle(fontSize: 12, color: context.colors.textMuted)),
                                  subtitle: Text(
                                    d.codeInvitation,
                                    style: TextStyle(
                                        fontSize: 18, fontWeight: FontWeight.w800, color: context.colors.accentText, letterSpacing: 2),
                                  ),
                                  trailing: IconButton(
                                    icon: Icon(Icons.copy, color: context.colors.accentText),
                                    onPressed: () {
                                      Clipboard.setData(ClipboardData(text: d.codeInvitation));
                                      showSnack(context, 'Code copié : ${d.codeInvitation}');
                                    },
                                  ),
                                ),
                              ),
                              if (isOrganizer) ...[
                                const SizedBox(height: 8),
                                FilledButton(
                                  onPressed: () => context.push('/darets/${d.id}/order'),
                                  child: const Text('Fixer l’ordre de passage'),
                                ),
                              ],
                              const SizedBox(height: 12),
                            ],
                            SegmentedToggle(
                              labels: const ['Membres', 'Tours', 'Cotisations'],
                              index: _tab,
                              onChanged: (i) => setState(() => _tab = i),
                            ),
                            const SizedBox(height: 14),
                            if (_tab == 0)
                              _MembersTab(
                                daret: d,
                                isOrganizer: isOrganizer,
                                pendingCount: pendingMembers,
                                onChanged: _reload,
                              )
                            else if (_tab == 1)
                              _CyclesTab(daret: d, isOrganizer: isOrganizer, onChanged: _reload)
                            else
                              _ContributionsTab(daretId: d.id),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (activeCycle != null)
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    border: Border(top: BorderSide(color: context.colors.divider)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: FilledButton(
                      onPressed: () => context.push(
                        '/pay',
                        extra: PayArgs(
                          cycleId: activeCycle.id,
                          daretId: d.id,
                          daretNom: d.nom,
                          montant: d.montant,
                          dateEcheance: activeCycle.dateEcheance,
                          statut: 'EN_ATTENTE',
                          currentScore: me?.score ?? 100,
                        ),
                      ),
                      child: const Text('Payer ma cotisation'),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Écran 18 : Daret terminée (F-19, RG-05, RG-10).
class _CompletedDaretView extends StatelessWidget {
  final Daret daret;
  final UserModel? me;
  final VoidCallback onBack;
  const _CompletedDaretView({required this.daret, required this.me, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        ZelligeHeader(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(onPressed: onBack, icon: Icon(Icons.arrow_back, color: context.colors.onMajorelle)),
                  const Spacer(),
                ],
              ),
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: context.colors.onMajorelle,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(Icons.check, color: context.colors.success, size: 32),
              ),
              const SizedBox(height: 16),
              Text(
                'Cycle terminé',
                style: TextStyle(color: context.colors.onMajorelle, fontSize: 26, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                '${daret.nom} · ${daret.nombreMembres} tours clôturés',
                style: TextStyle(color: context.colors.onMajorelle.withValues(alpha: 0.85), fontSize: 13),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Versé', style: TextStyle(fontSize: 12, color: context.colors.textMuted)),
                            const SizedBox(height: 4),
                            Text(formatMad(daret.cagnotte),
                                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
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
                            Text('Reçu', style: TextStyle(fontSize: 12, color: context.colors.textMuted)),
                            const SizedBox(height: 4),
                            Text(formatMad(daret.cagnotte),
                                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    "Chacun a reçu exactement ce qu'il a versé, sans intérêt ni frais.",
                    style: TextStyle(fontSize: 13, color: context.colors.textMuted),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  title: const Text('Score final', style: TextStyle(fontWeight: FontWeight.w700)),
                  trailing: StatusChip(
                    label: '${(me?.score ?? 100).toStringAsFixed(0)}/100',
                    color: context.colors.success,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.push('/darets/new'),
                child: const Text('Relancer une daret'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => context.push('/contributions'),
                child: const Text("Voir l'historique"),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MembersTab extends ConsumerWidget {
  final Daret daret;
  final bool isOrganizer;
  final int pendingCount;
  final VoidCallback onChanged;
  const _MembersTab({
    required this.daret,
    required this.isOrganizer,
    required this.pendingCount,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(membersProvider(daret.id));
    return AsyncView<List<Member>>(
      value: async,
      onRetry: () => ref.invalidate(membersProvider(daret.id)),
      data: (list) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isOrganizer) ...[
            OutlinedButton.icon(
              onPressed: () async {
                await context.push('/darets/${daret.id}/members');
                onChanged();
              },
              icon: const Icon(Icons.manage_accounts_outlined),
              label: Text(
                pendingCount > 0 ? 'Gérer les membres ($pendingCount demande${pendingCount > 1 ? 's' : ''})' : 'Gérer les membres',
              ),
            ),
            const SizedBox(height: 10),
          ],
          for (final m in list)
            Card(
              child: ListTile(
                leading: m.ordrePassage != null
                    ? CircleAvatar(
                        radius: 16,
                        backgroundColor: context.colors.primarySoft,
                        child: Text('${m.ordrePassage}',
                            style: TextStyle(color: context.colors.accentText, fontWeight: FontWeight.w700, fontSize: 13)),
                      )
                    : InitialsAvatar(name: m.nom, radius: 18),
                title: Text(m.nom, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('Score ${m.score.toStringAsFixed(0)}', style: TextStyle(fontSize: 12, color: context.colors.textMuted)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StatusChip(label: memberStatutLabel(m.statut), color: statusColor(context, m.statut)),
                    if (isOrganizer && daret.statut == 'OUVERTE' && m.statut == 'EN_ATTENTE')
                      IconButton(
                        icon: Icon(Icons.check_circle_outline, color: context.colors.success),
                        tooltip: 'Accepter',
                        onPressed: () async {
                          final ok = await runAction(
                            context,
                            () => ref.read(repoProvider).setMemberStatus(daret.id, m.membershipId, 'ACTIF'),
                          );
                          if (ok) onChanged();
                        },
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Frise des tours : Clôturé (vert), En cours (bleu + barre), À venir (gris).
class _CyclesTab extends ConsumerWidget {
  final Daret daret;
  final bool isOrganizer;
  final VoidCallback onChanged;
  const _CyclesTab({required this.daret, required this.isOrganizer, required this.onChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (daret.statut == 'OUVERTE') {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Les tours seront générés une fois l’ordre de passage fixé.',
              style: TextStyle(color: context.colors.textMuted)),
        ),
      );
    }
    final async = ref.watch(cyclesProvider(daret.id));
    return AsyncView<List<CycleItem>>(
      value: async,
      onRetry: () => ref.invalidate(cyclesProvider(daret.id)),
      data: (list) => Column(
        children: [
          for (final c in list)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.statut == 'CLOTURE'
                          ? context.colors.successSoft
                          : c.statut == 'EN_COURS'
                              ? context.colors.majorelle
                              : context.colors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: c.statut == 'A_VENIR' ? context.colors.border : Colors.transparent,
                      ),
                    ),
                    child: c.statut == 'CLOTURE'
                        ? Icon(Icons.check, size: 15, color: context.colors.success)
                        : Text(
                            '${c.numero}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: c.statut == 'EN_COURS' ? context.colors.onMajorelle : context.colors.textMuted,
                            ),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Tour ${c.numero} · ${c.beneficiaireNom}',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: context.colors.textPrimary),
                              ),
                            ),
                            if (isOrganizer && c.statut == 'EN_COURS')
                              TextButton(
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed: () async {
                                  final ok = await runAction(
                                    context,
                                    () => ref.read(repoProvider).closeCycle(c.id),
                                    success: 'Tour clôturé',
                                  );
                                  if (ok) onChanged();
                                },
                                child: const Text('Clôturer', style: TextStyle(fontSize: 12)),
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          c.statut == 'CLOTURE'
                              ? 'Clôturé le ${formatDate(c.dateEcheance)}'
                              : c.statut == 'EN_COURS'
                                  ? '${c.payees} sur ${c.total} ont cotisé · ${formatDate(c.dateEcheance)}'
                                  : 'À venir · ${formatDate(c.dateEcheance)}',
                          style: TextStyle(fontSize: 12, color: context.colors.textMuted),
                        ),
                        if (c.statut == 'EN_COURS') ...[
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: c.total == 0 ? 0 : (c.payees / c.total).clamp(0.0, 1.0),
                              minHeight: 5,
                              backgroundColor: context.colors.track,
                              valueColor: AlwaysStoppedAnimation<Color>(context.colors.progress),
                            ),
                          ),
                        ],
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

class _ContributionsTab extends ConsumerWidget {
  final int daretId;
  const _ContributionsTab({required this.daretId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(contributionsProvider);
    return AsyncView<PageData<ContributionItem>>(
      value: async,
      onRetry: () => ref.invalidate(contributionsProvider),
      data: (page) {
        final items = page.items.where((c) => c.daretId == daretId).toList();
        if (items.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Aucune cotisation pour cette daret.', style: TextStyle(color: context.colors.textMuted)),
            ),
          );
        }
        return Column(
          children: [
            for (final c in items)
              Card(
                child: ListTile(
                  title: Text('Tour ${c.cycleNumero} · ${formatMad(c.montant)}',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(c.codeRecu ?? 'Échéance ${formatDate(c.dateEcheance)}',
                      style: TextStyle(fontSize: 12, color: context.colors.textMuted)),
                  trailing: StatusChip(label: paymentStatutLabel(c.statut), color: statusColor(context, c.statut)),
                  onTap: c.statut == 'PAYE' ? () => context.push('/receipt/${c.id}') : null,
                ),
              ),
          ],
        );
      },
    );
  }
}
