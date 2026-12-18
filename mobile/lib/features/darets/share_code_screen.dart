import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../shared/widgets.dart';
import '../../shared/zellige_header.dart';
import 'darets_repository.dart';
import 'models.dart';

/// Écran 3b : Partage du code d'invitation juste après la création.
class ShareCodeScreen extends ConsumerWidget {
  final int daretId;
  const ShareCodeScreen({super.key, required this.daretId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(daretProvider(daretId));
    return Scaffold(
      body: AsyncView<Daret>(
        value: async,
        onRetry: () => ref.invalidate(daretProvider(daretId)),
        data: (d) => ListView(
          padding: EdgeInsets.zero,
          children: [
            ZelligeHeader(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => context.go('/'),
                        icon: Icon(Icons.close, color: context.colors.onMajorelle),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: context.colors.onMajorelle.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('Daret créée',
                            style: TextStyle(color: context.colors.onMajorelle, fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                      const Spacer(),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    d.nom,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.colors.onMajorelle, fontSize: 26, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Invitez ${d.nombreMembres - 1} personnes à la rejoindre',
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
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                      child: Column(
                        children: [
                          Text("Code d'invitation", style: TextStyle(fontSize: 12, color: context.colors.textMuted)),
                          const SizedBox(height: 10),
                          SelectableText(
                            d.codeInvitation,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: context.colors.accentText,
                              letterSpacing: 4,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "Valable jusqu'au démarrage",
                            style: TextStyle(fontSize: 12, color: context.colors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () {
                      final msg = 'Rejoins ma daret "${d.nom}" sur Daret avec le code : ${d.codeInvitation}';
                      Clipboard.setData(ClipboardData(text: msg));
                      showSnack(context, 'Invitation copiée dans le presse-papiers');
                    },
                    icon: const Icon(Icons.share_outlined, size: 18),
                    label: const Text('Partager le code'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: d.codeInvitation));
                      showSnack(context, 'Code copié : ${d.codeInvitation}');
                    },
                    child: const Text('Copier le code'),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: ListTile(
                      title: const Text('Membres', style: TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('${d.membresInscrits} sur ${d.nombreMembres} inscrits',
                          style: TextStyle(fontSize: 12, color: context.colors.textMuted)),
                      trailing: InitialsAvatar(
                        name: d.organisateurNom,
                        radius: 16,
                        backgroundColor: context.colors.saffronSoft,
                        textColor: context.colors.saffronSoftText,
                      ),
                      onTap: () => context.pushReplacement('/darets/${d.id}'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => context.pushReplacement('/darets/${d.id}'),
                    child: Text('Voir le détail de la daret →',
                        style: TextStyle(color: context.colors.accentText, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
