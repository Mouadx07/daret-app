import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api_error.dart';
import '../../core/theme.dart';
import '../../shared/app_card.dart';
import '../../shared/buttons.dart';
import '../../shared/screen_header.dart';
import '../../shared/status.dart';
import '../../shared/widgets.dart';
import '../home/home_screen.dart';
import 'daret_form.dart';
import 'darets_repository.dart';

/// Modifier ou annuler une daret, tant qu'elle n'a pas démarré (F-07).
class EditDaretScreen extends ConsumerWidget {
  final int daretId;
  const EditDaretScreen({super.key, required this.daretId});

  Future<void> _cancelDaret(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Annuler la daret ?'),
        content: const Text('Les membres seront prévenus. Cette action est définitive.'),
        actions: [
          LinkButton(label: 'Retour', fontSize: 14, onPressed: () => c.pop(false)),
          LinkButton.danger(label: 'Annuler la daret', onPressed: () => c.pop(true)),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;
    final ok = await runAction(
      context,
      () => ref.read(repoProvider).cancelDaret(daretId),
      success: 'Daret annulée',
    );
    if (ok && context.mounted) {
      ref.invalidate(homeDaretsProvider);
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(daretProvider(daretId));
    final top = MediaQuery.paddingOf(context).top + 16;
    return async.when(
      loading: () => Scaffold(
        body: Padding(
          padding: EdgeInsets.fromLTRB(16, top, 16, 0),
          child: const Column(
            children: [
              ScreenHeader(title: 'Modifier la daret'),
              SizedBox(height: 16),
              SkeletonBox(height: 250, radius: 28),
              SizedBox(height: 26),
              SkeletonBox(height: 110, radius: 20),
            ],
          ),
        ),
      ),
      error: (e, _) => Scaffold(
        body: Padding(
          padding: EdgeInsets.fromLTRB(16, top, 16, 0),
          child: Column(
            children: [
              const ScreenHeader(title: 'Modifier la daret'),
              Expanded(
                  child: ErrorView(message: errorMessage(e), onRetry: () => ref.invalidate(daretProvider(daretId)))),
            ],
          ),
        ),
      ),
      data: (d) => DaretForm(
        title: 'Modifier la daret',
        submitLabel: 'Enregistrer',
        submitSubtitle: 'Les membres verront les nouveaux réglages',
        initial: DaretFormValues(
          nom: d.nom,
          montant: d.montant,
          periodicite: d.periodicite,
          nombreMembres: d.nombreMembres,
          dateDebut: d.dateDebut,
        ),
        notice: AppCard.info(
          color: context.colors.saffronSoft,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 20, color: context.colors.saffronSoftText),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Modifiable tant que la daret n'a pas démarré.",
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: context.colors.saffronSoftText),
                ),
              ),
            ],
          ),
        ),
        footer: MenuRow(
          leading: const ToneIcon(Icons.block_rounded, tone: PillTone.danger),
          title: 'Annuler la daret',
          titleColor: context.colors.danger,
          subtitle: 'Définitif. Les membres seront prévenus.',
          onTap: () => _cancelDaret(context, ref),
        ),
        onSubmit: (v) async {
          final ok = await runAction(
            context,
            () => ref.read(repoProvider).updateDaret(
                  daretId,
                  nom: v.nom,
                  montant: v.montant,
                  periodicite: v.periodicite,
                  nombreMembres: v.nombreMembres,
                  dateDebut: v.dateDebut,
                ),
            success: 'Daret mise à jour',
          );
          if (ok && context.mounted) {
            ref.invalidate(daretProvider(daretId));
            ref.invalidate(homeDaretsProvider);
            context.pop();
          }
        },
      ),
    );
  }
}
