import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../shared/app_card.dart';
import '../../shared/buttons.dart';
import '../../shared/icon_circle_button.dart';
import '../../shared/screen_header.dart';
import '../../shared/status.dart';
import '../../shared/widgets.dart';
import '../../shared/zellige_motif.dart';
import '../darets/darets_repository.dart';
import '../darets/models.dart';

/// Groupe d'une notification selon sa date d'envoi.
enum NotificationGroup { today, week, earlier }

NotificationGroup notificationGroupOf(DateTime sent, {DateTime? now}) {
  final days = -daysUntil(sent, now: now);
  if (days <= 0) return NotificationGroup.today;
  if (days < 7) return NotificationGroup.week;
  return NotificationGroup.earlier;
}

const _groupLabels = {
  NotificationGroup.today: "Aujourd'hui",
  NotificationGroup.week: 'Cette semaine',
  NotificationGroup.earlier: 'Plus tôt',
};

const _weekdays = ['lun.', 'mar.', 'mer.', 'jeu.', 'ven.', 'sam.', 'dim.'];

String _hour(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// Centre de notifications groupées par période (F-25 à F-27).
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  Future<void> _markAllRead(BuildContext context, WidgetRef ref, List<AppNotification> items) async {
    final unread = items.where((n) => !n.lue).toList();
    if (unread.isEmpty) return;
    await runAction(context, () async {
      final repo = ref.read(repoProvider);
      for (final n in unread) {
        await repo.markRead(n.id);
      }
    }, success: 'Toutes les notifications sont lues');
    ref.invalidate(notificationsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(notificationsProvider);
    final unread = async.valueOrNull?.where((n) => !n.lue).length ?? 0;
    final top = MediaQuery.paddingOf(context).top + 16;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(notificationsProvider);
          await ref.read(notificationsProvider.future);
        },
        child: ListView(
          padding: EdgeInsets.fromLTRB(16, top, 16, 24),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: PageTitle(
                title: 'Notifications',
                caption: unread > 0 ? '$unread non lue${unread > 1 ? 's' : ''}' : 'Tout est lu',
                trailing: unread > 0
                    ? LinkButton(label: 'Tout lire', onPressed: () => _markAllRead(context, ref, async.value!))
                    : null,
              ),
            ),
            const SizedBox(height: 18),
            AsyncView<List<AppNotification>>(
              value: async,
              onRetry: () => ref.invalidate(notificationsProvider),
              loading: const Column(
                children: [
                  SkeletonBox(height: 72, radius: 20),
                  SizedBox(height: 8),
                  SkeletonBox(height: 72, radius: 20),
                  SizedBox(height: 8),
                  SkeletonBox(height: 72, radius: 20),
                ],
              ),
              data: (items) {
                if (items.isEmpty) {
                  return const EmptyState(
                    icon: Icons.notifications_none_rounded,
                    title: 'Aucune notification',
                    message: 'Rappels, paiements reçus et tours à venir apparaîtront ici.',
                  );
                }
                final sorted = [...items]..sort((a, b) => b.dateEnvoi.compareTo(a.dateEnvoi));
                final groups = <NotificationGroup, List<AppNotification>>{};
                for (final n in sorted) {
                  groups.putIfAbsent(notificationGroupOf(n.dateEnvoi), () => []).add(n);
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final g in NotificationGroup.values)
                      if (groups[g] != null) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
                          child: MicroLabel(_groupLabels[g]!),
                        ),
                        for (final n in groups[g]!) ...[
                          _NotificationTile(notification: n, group: g),
                          const SizedBox(height: 8),
                        ],
                        const SizedBox(height: 10),
                      ],
                    if (items.any((n) => !n.lue))
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          'Glissez une notification vers la droite pour la marquer comme lue.',
                          textAlign: TextAlign.center,
                          style: context.text.bodySmall!.copyWith(color: context.colors.textFaint),
                        ),
                      ),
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

/// Notification : icône du type, message, heure, point safran si non lue.
/// Toucher la marque comme lue et ouvre la daret liée ; glisser la marque comme lue.
class _NotificationTile extends ConsumerWidget {
  final AppNotification notification;
  final NotificationGroup group;
  const _NotificationTile({required this.notification, required this.group});

  Future<void> _markRead(BuildContext context, WidgetRef ref) async {
    if (notification.lue) return;
    await runAction(context, () => ref.read(repoProvider).markRead(notification.id));
    ref.invalidate(notificationsProvider);
  }

  String get _time {
    final d = notification.dateEnvoi;
    return switch (group) {
      NotificationGroup.today => _hour(d),
      NotificationGroup.week => '${_weekdays[d.weekday - 1]} ${_hour(d)}',
      NotificationGroup.earlier => formatDayMonth(d),
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final n = notification;

    final tile = AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      onTap: () async {
        await _markRead(context, ref);
        if (n.daretId != null && context.mounted) context.push('/darets/${n.daretId}');
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TypeIcon(type: n.type),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  n.message,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.35,
                    fontWeight: n.lue ? FontWeight.w500 : FontWeight.w700,
                    color: n.lue ? c.textMuted : c.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(_time, style: context.text.bodySmall!.copyWith(fontFeatures: AppFonts.tabular)),
              ],
            ),
          ),
          if (!n.lue) ...[
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Semantics(label: 'Non lue', child: UnreadDot(borderColor: c.surface)),
            ),
          ],
        ],
      ),
    );

    if (n.lue) return tile;
    return Dismissible(
      key: ValueKey('notif-${n.id}'),
      direction: DismissDirection.startToEnd,
      // La ligne reste en place : glisser ne fait que la marquer comme lue.
      confirmDismiss: (_) async {
        await _markRead(context, ref);
        return false;
      },
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(20)),
        child: Row(
          children: [
            Icon(Icons.done_all_rounded, size: 20, color: c.primarySoftText),
            const SizedBox(width: 8),
            Text('Marquer comme lue',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.primarySoftText)),
          ],
        ),
      ),
      child: tile,
    );
  }
}

class _TypeIcon extends StatelessWidget {
  final String type;
  const _TypeIcon({required this.type});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (type == 'VOTRE_TOUR') {
      // L'étoile safran est l'icône « Votre tour ».
      return Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: c.saffronSoft, shape: BoxShape.circle),
        child: ZelligeStar(size: 24, holeColor: c.saffronSoft),
      );
    }
    final (icon, tone) = switch (type) {
      'RAPPEL_ECHEANCE' => (Icons.event_outlined, PillTone.saffron),
      'PAIEMENT_RECU' => (Icons.payments_outlined, PillTone.success),
      'ORDRE_FIXE' => (Icons.shuffle_rounded, PillTone.primary),
      'INVITATION' => (Icons.person_add_alt_outlined, PillTone.primary),
      _ => (Icons.notifications_none_rounded, PillTone.primary),
    };
    return ToneIcon(icon, tone: tone);
  }
}
