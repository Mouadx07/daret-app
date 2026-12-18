import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../shared/widgets.dart';
import '../darets/darets_repository.dart';
import '../darets/models.dart';

/// Écran 10 : Centre de notifications groupées par jour (F-25 à F-27).
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  (IconData, Color, Color) _style(String type) => switch (type) {
        'RAPPEL_ECHEANCE' => (Icons.calendar_today_outlined, kSaffronSoft, kSaffronText),
        'PAIEMENT_RECU' => (Icons.payments_outlined, kEmeraldSoft, kEmerald),
        'VOTRE_TOUR' => (Icons.account_balance_wallet_outlined, kPrimarySoft, kPrimary),
        'ORDRE_FIXE' => (Icons.grid_view_rounded, kPrimarySoft, kPrimary),
        _ => (Icons.person_outline, kPrimarySoft, kPrimary),
      };

  bool _isToday(DateTime d) {
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  Future<void> _markAllRead(BuildContext context, WidgetRef ref, List<AppNotification> items) async {
    final unread = items.where((n) => !n.lue).toList();
    if (unread.isEmpty) return;
    await runAction(context, () async {
      final repo = ref.read(repoProvider);
      for (final n in unread) {
        await repo.markRead(n.id);
      }
    }, success: 'Toutes les notifications marquées comme lues');
    ref.invalidate(notificationsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(notificationsProvider);
    return Scaffold(
      body: SafeArea(
        child: AsyncView<List<AppNotification>>(
          value: async,
          onRetry: () => ref.invalidate(notificationsProvider),
          data: (items) {
            final today = items.where((n) => _isToday(n.dateEnvoi)).toList();
            final earlier = items.where((n) => !_isToday(n.dateEnvoi)).toList();

            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(notificationsProvider);
                await ref.read(notificationsProvider.future);
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                children: [
                  Row(
                    children: [
                      Text(
                        tr(context, 'Notifications', 'الإشعارات'),
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                      ),
                      const Spacer(),
                      if (items.any((n) => !n.lue))
                        GestureDetector(
                          onTap: () => _markAllRead(context, ref, items),
                          child: Text(
                            tr(context, 'Tout lire', 'قراءة الكل'),
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kPrimary),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (items.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('Aucune notification.', style: TextStyle(color: kTextMuted)),
                      ),
                    )
                  else ...[
                    if (today.isNotEmpty) ...[
                      const Text("Aujourd'hui",
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: kTextMuted)),
                      const SizedBox(height: 6),
                      for (final n in today) _NotifCard(n: n, style: _style(n.type), ref: ref),
                      const SizedBox(height: 12),
                    ],
                    if (earlier.isNotEmpty) ...[
                      const Text('Plus tôt',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: kTextMuted)),
                      const SizedBox(height: 6),
                      for (final n in earlier) _NotifCard(n: n, style: _style(n.type), ref: ref),
                    ],
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NotifCard extends StatelessWidget {
  final AppNotification n;
  final (IconData, Color, Color) style;
  final WidgetRef ref;
  const _NotifCard({required this.n, required this.style, required this.ref});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: n.lue
            ? null
            : () async {
                await runAction(context, () => ref.read(repoProvider).markRead(n.id));
                ref.invalidate(notificationsProvider);
              },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: style.$2, borderRadius: BorderRadius.circular(10)),
                child: Icon(style.$1, color: style.$3, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n.message,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: n.lue ? FontWeight.w500 : FontWeight.w700,
                        color: kTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatDateTime(n.dateEnvoi),
                      style: const TextStyle(fontSize: 12, color: kTextMuted),
                    ),
                  ],
                ),
              ),
              if (!n.lue) ...[
                const SizedBox(width: 8),
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: const BoxDecoration(color: kSaffron, shape: BoxShape.circle),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
