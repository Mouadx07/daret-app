import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../shared/widgets.dart';
import 'darets_repository.dart';
import 'models.dart';

/// Écran 6 : Fixation de l'ordre de passage avec tirage animé (F-15, F-16, RG-06).
class OrderScreen extends ConsumerStatefulWidget {
  final int daretId;
  const OrderScreen({super.key, required this.daretId});

  @override
  ConsumerState<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends ConsumerState<OrderScreen> {
  int _mode = 0; // 0: Tirage au sort, 1: Ordre manuel
  List<Member>? _members;
  bool _saving = false;

  List<(Color, Color)> _badgeColors(AppColors c) => [
        (c.majorelle, c.onMajorelle),
        (c.primarySoft, c.primarySoftText),
        (c.saffronSoft, c.saffronSoftText),
        (c.successSoft, c.success),
      ];

  Future<void> _submit() async {
    setState(() => _saving = true);
    final repo = ref.read(repoProvider);

    Timer? shuffleTimer;
    if (_mode == 0 && _members != null && _members!.length > 1) {
      final rng = Random();
      shuffleTimer = Timer.periodic(const Duration(milliseconds: 120), (_) {
        if (!mounted) return;
        setState(() => _members!.shuffle(rng));
      });
    }

    final ok = await runAction(
      context,
      () async {
        if (_mode == 0) {
          await Future.wait([
            repo.draw(widget.daretId),
            Future.delayed(const Duration(milliseconds: 1200)),
          ]);
        } else {
          await repo.setOrder(widget.daretId, _members!.map((m) => m.membershipId).toList());
        }
      },
      success: _mode == 0 ? 'Tirage effectué !' : "L'ordre de passage est fixé.",
    );

    shuffleTimer?.cancel();
    if (mounted) setState(() => _saving = false);
    if (ok && mounted) {
      ref.invalidate(daretProvider(widget.daretId));
      ref.invalidate(membersProvider(widget.daretId));
      ref.invalidate(cyclesProvider(widget.daretId));
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(membersProvider(widget.daretId));
    return Scaffold(
      appBar: AppBar(title: const Text('Ordre de passage')),
      body: AsyncView<List<Member>>(
        value: async,
        onRetry: () => ref.invalidate(membersProvider(widget.daretId)),
        data: (all) {
          _members ??= all.where((m) => m.statut == 'ACTIF').toList();
          final list = _members!;
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              children: [
                SegmentedToggle(
                  labels: const ['Tirage au sort', 'Ordre manuel'],
                  index: _mode,
                  onChanged: _saving ? (_) {} : (i) => setState(() => _mode = i),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: _mode == 1
                      ? ReorderableListView.builder(
                          itemCount: list.length,
                          onReorder: (oldIndex, newIndex) {
                            setState(() {
                              if (newIndex > oldIndex) newIndex -= 1;
                              list.insert(newIndex, list.removeAt(oldIndex));
                            });
                          },
                          itemBuilder: (_, i) {
                            final badges = _badgeColors(context.colors);
                            final pair = badges[i % badges.length];
                            return Card(
                              key: ValueKey(list[i].membershipId),
                              child: ListTile(
                                leading: CircleAvatar(
                                  radius: 15,
                                  backgroundColor: pair.$1,
                                  child: Text('${i + 1}',
                                      style: TextStyle(color: pair.$2, fontWeight: FontWeight.w700, fontSize: 13)),
                                ),
                                title: Text(list[i].nom, style: const TextStyle(fontWeight: FontWeight.w700)),
                                trailing: Icon(Icons.drag_indicator, color: context.colors.textMuted),
                              ),
                            );
                          },
                        )
                      : ListView(
                          children: [
                            for (var i = 0; i < list.length; i++)
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 110),
                                child: Card(
                                  key: ValueKey('${list[i].membershipId}_$i'),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      radius: 15,
                                      backgroundColor: _badgeColors(context.colors)[i % 4].$1,
                                      child: Text(
                                        '${i + 1}',
                                        style: TextStyle(
                                          color: _badgeColors(context.colors)[i % 4].$2,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    title: Text(list[i].nom, style: const TextStyle(fontWeight: FontWeight.w700)),
                                  ),
                                ),
                              ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: context.colors.successSoft,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.verified_user_outlined, color: context.colors.success, size: 20),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Tirage vérifiable',
                                            style: TextStyle(fontWeight: FontWeight.w700, color: context.colors.success, fontSize: 13)),
                                        Text('Graine cryptographique enregistrée au lancement',
                                            style: TextStyle(fontSize: 12, color: context.colors.success)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _saving || list.length < 3 ? null : _submit,
                  icon: Icon(_mode == 0 ? Icons.casino_outlined : Icons.check, size: 18),
                  label: Text(_saving
                      ? (_mode == 0 ? 'Tirage en cours...' : 'Enregistrement...')
                      : _mode == 0
                          ? 'Lancer le tirage'
                          : "Valider l'ordre"),
                ),
                const SizedBox(height: 8),
                Text(
                  "L'ordre est figé au démarrage.",
                  style: TextStyle(fontSize: 12, color: context.colors.textMuted),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
