import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/format.dart';
import '../../shared/widgets.dart';
import '../darets/darets_repository.dart';
import '../darets/models.dart';

const _seenKey = 'notifications_tour_vues';
final _inFlight = <int>{};

/// Affiche "C'est votre tour" pour la première notification VOTRE_TOUR non lue
/// qui n'a pas encore été montrée. Chaque notification n'est affichée qu'une fois
/// (identifiants retenus dans les préférences locales).
Future<void> maybeShowYourTurn(
  BuildContext context,
  WidgetRef ref,
  List<AppNotification> notifications,
  String userName,
) async {
  final candidates =
      notifications.where((n) => !n.lue && n.type == 'VOTRE_TOUR' && n.daretId != null && !_inFlight.contains(n.id));
  if (candidates.isEmpty) return;

  final repo = ref.read(repoProvider);
  SharedPreferences? prefs;
  var seen = <String>{};
  try {
    prefs = await SharedPreferences.getInstance();
    seen = (prefs.getStringList(_seenKey) ?? const []).toSet();
  } catch (_) {
    // Préférences indisponibles : la fenêtre ne s'affiche qu'une fois par session.
  }
  final notif = candidates.where((n) => !seen.contains('${n.id}')).firstOrNull;
  if (notif == null) return;

  _inFlight.add(notif.id);
  try {
    final daretId = notif.daretId!;
    final daret = await repo.getDaret(daretId);
    final cycles = await repo.cycles(daretId);
    final cycle = cycles.where((c) => c.numero == daret.maPosition).firstOrNull ??
        cycles.where((c) => c.statut == 'EN_COURS').firstOrNull;
    if (cycle == null || !context.mounted) return;

    await prefs?.setStringList(_seenKey, [...seen, '${notif.id}']);
    if (!context.mounted) return;
    await showYourTurnDialog(
      context,
      firstName: firstNameOf(userName),
      daretName: daret.nom,
      cycleNumero: cycle.numero,
      cagnotte: cycle.cagnotte,
      membersCount: cycle.total,
      paidCount: cycle.payees,
      isCurrent: cycle.statut == 'EN_COURS',
      onViewDetail: () {
        repo.markRead(notif.id).then((_) => ref.invalidate(notificationsProvider), onError: (_) {});
        context.push('/darets/$daretId');
      },
    );
  } catch (_) {
    // Échec réseau : on réessaiera au prochain chargement des notifications.
  } finally {
    _inFlight.remove(notif.id);
  }
}
