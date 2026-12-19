import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../shared/widgets.dart';
import '../home/home_screen.dart';
import 'daret_form.dart';
import 'darets_repository.dart';
import 'models.dart';

class CreateDaretScreen extends ConsumerWidget {
  const CreateDaretScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DaretForm(
      title: 'Nouvelle daret',
      submitLabel: 'Créer la daret',
      submitSubtitle: "Vous recevrez un code d'invitation",
      onSubmit: (v) async {
        Daret? created;
        final ok = await runAction(context, () async {
          created = await ref.read(repoProvider).createDaret(
                nom: v.nom,
                montant: v.montant,
                periodicite: v.periodicite,
                nombreMembres: v.nombreMembres,
                dateDebut: v.dateDebut,
              );
        });
        if (ok && created != null) {
          ref.invalidate(homeDaretsProvider);
          ref.invalidate(dashboardProvider);
          if (context.mounted) context.pushReplacement('/darets/share/${created!.id}');
        }
      },
    );
  }
}
