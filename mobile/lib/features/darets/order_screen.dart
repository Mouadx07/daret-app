import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api_error.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../shared/app_card.dart';
import '../../shared/buttons.dart';
import '../../shared/screen_header.dart';
import '../../shared/status.dart';
import '../../shared/widgets.dart';
import '../auth/auth_controller.dart';
import 'daret_form.dart';
import 'darets_repository.dart';
import 'models.dart';

enum _DrawPhase { idle, shuffling, settled }

/// Fixation de l'ordre de passage : tirage animé ou ordre manuel (F-15, F-16, RG-06).
class OrderScreen extends ConsumerStatefulWidget {
  final int daretId;
  const OrderScreen({super.key, required this.daretId});

  @override
  ConsumerState<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends ConsumerState<OrderScreen> {
  int _mode = 0; // 0 : tirage au sort, 1 : ordre manuel
  List<Member>? _members;
  bool _saving = false;
  _DrawPhase _phase = _DrawPhase.idle;
  Timer? _shuffle;

  @override
  void dispose() {
    _shuffle?.cancel();
    super.dispose();
  }

  void _invalidate() {
    ref.invalidate(daretProvider(widget.daretId));
    ref.invalidate(membersProvider(widget.daretId));
    ref.invalidate(cyclesProvider(widget.daretId));
  }

  Future<void> _draw() async {
    final repo = ref.read(repoProvider);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    setState(() {
      _saving = true;
      _phase = _DrawPhase.shuffling;
    });
    if (!reduceMotion) {
      final rng = math.Random();
      _shuffle = Timer.periodic(const Duration(milliseconds: 320), (_) {
        if (mounted) setState(() => _members!.shuffle(rng));
      });
    }
    try {
      await Future.wait([
        repo.draw(widget.daretId),
        Future.delayed(Duration(milliseconds: reduceMotion ? 0 : 1900)),
      ]);
      final fresh = await repo.members(widget.daretId);
      _shuffle?.cancel();
      final ordered = fresh.where((m) => m.statut == 'ACTIF').toList()
        ..sort((a, b) => (a.ordrePassage ?? 999).compareTo(b.ordrePassage ?? 999));
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      setState(() {
        _members = ordered;
        _phase = _DrawPhase.settled;
        _saving = false;
      });
      _invalidate();
    } catch (e) {
      _shuffle?.cancel();
      if (!mounted) return;
      setState(() {
        _phase = _DrawPhase.idle;
        _saving = false;
      });
      showSnack(context, errorMessage(e));
    }
  }

  Future<void> _saveManual() async {
    setState(() => _saving = true);
    final ok = await runAction(
      context,
      () => ref.read(repoProvider).setOrder(widget.daretId, _members!.map((m) => m.membershipId).toList()),
      success: "L'ordre de passage est fixé.",
    );
    if (mounted) setState(() => _saving = false);
    if (ok && mounted) {
      _invalidate();
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(membersProvider(widget.daretId));
    final daret = ref.watch(daretProvider(widget.daretId)).valueOrNull;
    final meId = ref.watch(authControllerProvider).user?.id;
    final pad = MediaQuery.paddingOf(context);

    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(top: pad.top + 16),
        child: AsyncView<List<Member>>(
          value: async,
          onRetry: () => ref.invalidate(membersProvider(widget.daretId)),
          errorHeader: const ScreenHeader(title: 'Ordre de passage'),
          errorPadding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          loading: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                ScreenHeader(title: 'Ordre de passage'),
                SizedBox(height: 24),
                SkeletonBox(height: 300, width: 300, radius: 150),
              ],
            ),
          ),
          data: (all) {
            _members ??= all.where((m) => m.statut == 'ACTIF').toList();
            final list = _members!;
            final settled = _phase == _DrawPhase.settled;
            final locked = _saving || settled;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      ScreenHeader(
                        title: 'Ordre de passage',
                        subtitle: daret == null ? null : '${daret.nom} · ${list.length} membres actifs',
                      ),
                      const SizedBox(height: 16),
                      SegmentedToggle(
                        labels: const ['Tirage au sort', 'Ordre manuel'],
                        index: _mode,
                        onChanged: locked ? (_) {} : (i) => setState(() => _mode = i),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: _mode == 1
                      ? _ManualList(
                          members: list,
                          meId: meId,
                          onReorder: (oldIndex, newIndex) => setState(() {
                            if (newIndex > oldIndex) newIndex -= 1;
                            list.insert(newIndex, list.removeAt(oldIndex));
                          }),
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                          children: [
                            Center(child: _DrawRing(members: list, phase: _phase, meId: meId)),
                            const SizedBox(height: 18),
                            if (settled)
                              _OrderSummary(members: list, daret: daret, meId: meId)
                            else
                              AppCard.info(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    const ToneIcon(Icons.verified_user_outlined, tone: PillTone.success),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('Tirage vérifiable', style: context.text.titleSmall),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Le serveur tire l’ordre et enregistre la graine aléatoire utilisée.',
                                            style: context.text.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, math.max(pad.bottom, 16) + 12),
                  child: settled
                      ? ActionButton(
                          label: 'Voir la daret',
                          subtitle: "L'ordre est fixé, le premier tour peut commencer",
                          onPressed: () => context.pop(),
                        )
                      : ActionButton(
                          label: _mode == 0 ? (_saving ? 'Tirage en cours…' : 'Lancer le tirage') : "Valider l'ordre",
                          subtitle:
                              list.length < 3 ? 'Il faut au moins 3 membres actifs' : "L'ordre sera figé au démarrage",
                          loading: _saving,
                          onPressed: list.length < 3 ? null : (_mode == 0 ? _draw : _saveManual),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Anneau du tirage : les avatars se mélangent sur le cercle, puis se posent
/// dans l'ordre tiré (le premier à midi, dans le sens des aiguilles d'une montre).
class _DrawRing extends StatefulWidget {
  final List<Member> members;
  final _DrawPhase phase;
  final int? meId;
  const _DrawRing({required this.members, required this.phase, required this.meId});

  static const double _size = 300;
  static const double _ring = 118;
  static const double _avatar = 44;

  @override
  State<_DrawRing> createState() => _DrawRingState();
}

class _DrawRingState extends State<_DrawRing> {
  /// Dernier angle visé par membre : le suivant est pris au plus court sur le cercle.
  final _angles = <int, double>{};

  double _targetAngle(int membershipId, int index, int total) {
    final slot = -math.pi / 2 + 2 * math.pi * index / total;
    final previous = _angles[membershipId];
    var target = slot;
    if (previous != null) {
      final turns = ((previous - slot) / (2 * math.pi)).round();
      target = slot + turns * 2 * math.pi;
    }
    return _angles[membershipId] = target;
  }

  @override
  Widget build(BuildContext context) {
    final members = widget.members;
    final phase = widget.phase;
    final meId = widget.meId;
    final c = context.colors;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final n = members.length;
    final settled = phase == _DrawPhase.settled;
    final duration = reduceMotion
        ? Duration.zero
        : settled
            ? const Duration(milliseconds: 750)
            : const Duration(milliseconds: 300);

    return Semantics(
      label: settled
          ? 'Ordre tiré : ${members.map((m) => m.nom).join(', ')}'
          : phase == _DrawPhase.shuffling
              ? 'Tirage en cours'
              : '$n membres à placer',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: _DrawRing._size,
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _TrackPainter(color: c.track))),
            Center(
              child: Container(
                width: 156,
                height: 156,
                decoration: BoxDecoration(color: c.surface, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MicroLabel(settled ? 'Ordre fixé' : 'Tirage'),
                    const SizedBox(height: 6),
                    if (phase == _DrawPhase.shuffling)
                      SizedBox.square(
                          dimension: 34, child: CircularProgressIndicator(strokeWidth: 3, color: c.progress))
                    else
                      Text(
                        settled && n > 0 ? '1er' : '$n',
                        style: context.text.displayMedium!.copyWith(fontSize: settled ? 34 : 44),
                      ),
                    const SizedBox(height: 6),
                    Text(
                      settled && n > 0
                          ? firstNameOf(members.first.nom)
                          : phase == _DrawPhase.shuffling
                              ? 'Mélange…'
                              : 'membres',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            for (var i = 0; i < n; i++)
              _positioned(
                index: i,
                total: n,
                duration: duration,
                child: _RingAvatar(
                  member: members[i],
                  number: settled ? i + 1 : null,
                  isMe: members[i].userId == meId,
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Avatar qui glisse le long de l'anneau jusqu'à sa place.
  Widget _positioned({required int index, required int total, required Duration duration, required Widget child}) {
    final id = (child as _RingAvatar).member.membershipId;
    const center = _DrawRing._size / 2;
    const half = _DrawRing._avatar / 2;
    return TweenAnimationBuilder<double>(
      key: ValueKey(id),
      tween: Tween(end: _targetAngle(id, index, total)),
      duration: duration,
      curve: Curves.easeOutCubic,
      child: child,
      builder: (_, angle, avatar) => Positioned(
        left: center + math.cos(angle) * _DrawRing._ring - half,
        top: center + math.sin(angle) * _DrawRing._ring - half,
        child: avatar!,
      ),
    );
  }
}

class _RingAvatar extends StatelessWidget {
  final Member member;
  final int? number;
  final bool isMe;
  const _RingAvatar({required this.member, required this.number, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final placed = number != null;
    return SizedBox.square(
      dimension: _DrawRing._avatar,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: _DrawRing._avatar,
            height: _DrawRing._avatar,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: placed ? c.progress : c.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: isMe ? c.accentText : (placed ? c.progress : c.border),
                width: isMe ? 2 : 1,
              ),
            ),
            child: Text(
              initialsOf(member.nom),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: placed ? c.onMajorelle : (isMe ? c.accentText : c.textPrimary),
              ),
            ),
          ),
          if (placed)
            Positioned(
              right: -4,
              top: -4,
              child: Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.border),
                ),
                child: Text(
                  '$number',
                  style: TextStyle(
                    fontFamily: AppFonts.display,
                    fontFeatures: AppFonts.tabular,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: c.textPrimary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TrackPainter extends CustomPainter {
  final Color color;
  const _TrackPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      size.center(Offset.zero),
      _DrawRing._ring,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _TrackPainter old) => old.color != color;
}

/// Résultat du tirage : n°, membre, date du tour.
class _OrderSummary extends StatelessWidget {
  final List<Member> members;
  final Daret? daret;
  final int? meId;
  const _OrderSummary({required this.members, required this.daret, required this.meId});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final d = daret;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (i, m) in members.indexed) ...[
            if (i > 0) Divider(height: 1, color: c.divider),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 30,
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontFamily: AppFonts.display,
                        fontFeatures: AppFonts.tabular,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      m.userId == meId ? 'Vous' : m.nom,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: m.userId == meId ? FontWeight.w800 : FontWeight.w600,
                        color: m.userId == meId ? c.accentText : c.textPrimary,
                      ),
                    ),
                  ),
                  if (d != null)
                    Text(
                      formatDayMonth(roundDate(d.dateDebut, d.periodicite, i)),
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: c.textMuted,
                          fontFeatures: AppFonts.tabular),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Ordre manuel : glisser la poignée (ou appui long sur la ligne) pour réordonner.
class _ManualList extends StatelessWidget {
  final List<Member> members;
  final int? meId;
  final ReorderCallback onReorder;
  const _ManualList({required this.members, required this.meId, required this.onReorder});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ReorderableListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      buildDefaultDragHandles: false,
      itemCount: members.length,
      onReorder: onReorder,
      proxyDecorator: (child, _, __) => Material(type: MaterialType.transparency, child: child),
      itemBuilder: (_, i) {
        final m = members[i];
        final isMe = m.userId == meId;
        return Padding(
          key: ValueKey(m.membershipId),
          padding: const EdgeInsets.only(bottom: 8),
          child: ReorderableDelayedDragStartListener(
            index: i,
            child: AppCard(
              padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isMe ? c.surface : c.primarySoft,
                      shape: BoxShape.circle,
                      border: isMe ? Border.all(color: c.accentText, width: 2) : null,
                    ),
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontFamily: AppFonts.display,
                        fontFeatures: AppFonts.tabular,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: isMe ? c.accentText : c.primarySoftText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(isMe ? '${m.nom} (vous)' : m.nom,
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.titleSmall),
                        const SizedBox(height: 2),
                        Text('Score ${m.score.toStringAsFixed(0)}', style: context.text.bodySmall),
                      ],
                    ),
                  ),
                  ReorderableDragStartListener(
                    index: i,
                    child: Semantics(
                      label: 'Déplacer ${m.nom}',
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Icon(Icons.drag_indicator_rounded, size: 22, color: c.textFaint),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
