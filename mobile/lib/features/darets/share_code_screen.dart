import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../shared/app_card.dart';
import '../../shared/buttons.dart';
import '../../shared/mini_dial.dart';
import '../../shared/qr_box.dart';
import '../../shared/screen_header.dart';
import '../../shared/widgets.dart';
import '../../shared/zellige_motif.dart';
import 'darets_repository.dart';
import 'join_daret_screen.dart';
import 'models.dart';

/// Partage du code d'invitation : grand code, QR, copie de l'invitation.
class ShareCodeScreen extends ConsumerWidget {
  final int daretId;
  const ShareCodeScreen({super.key, required this.daretId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(daretProvider(daretId));
    final top = MediaQuery.paddingOf(context).top + 16;
    return Scaffold(
      body: AsyncView<Daret>(
        value: async,
        onRetry: () => ref.invalidate(daretProvider(daretId)),
        errorHeader: const ScreenHeader(title: 'Inviter des membres'),
        loading: Padding(
          padding: EdgeInsets.fromLTRB(16, top, 16, 0),
          child: const Column(
            children: [
              ScreenHeader(title: 'Inviter des membres'),
              SizedBox(height: 16),
              SkeletonBox(height: 240, radius: 28),
              SizedBox(height: 12),
              SkeletonBox(height: 150, radius: 20),
            ],
          ),
        ),
        data: (d) {
          final c = context.colors;
          final soft = c.onMajorelle.withValues(alpha: 0.82);
          final free = d.nombreMembres - d.membresInscrits;
          return ListView(
            padding: EdgeInsets.fromLTRB(16, top, 16, 24),
            children: [
              ScreenHeader(title: 'Inviter des membres', subtitle: d.nom),
              const SizedBox(height: 16),
              HeroCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MicroLabel("Code d'invitation", color: c.onMajorelle.withValues(alpha: 0.72)),
                    const SizedBox(height: 10),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: SelectableText(
                        formatInviteCode(d.codeInvitation),
                        semanticsLabel: d.codeInvitation.split('').join(' '),
                        style: TextStyle(
                          fontFamily: AppFonts.display,
                          fontFeatures: AppFonts.tabular,
                          fontSize: 46,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 3,
                          height: 1.05,
                          color: c.onMajorelle,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      d.statut == 'OUVERTE'
                          ? "Valable jusqu'au démarrage · ${free > 0 ? '$free place${free > 1 ? 's' : ''} libre${free > 1 ? 's' : ''}' : 'complet'}"
                          : 'La daret a démarré : le code ne sert plus',
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: soft),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OnMajorelleButton(
                            label: "Copier l'invitation",
                            onPressed: () {
                              final msg = 'Rejoins ma daret « ${d.nom} » sur Daret avec le code : ${d.codeInvitation}';
                              Clipboard.setData(ClipboardData(text: msg));
                              showSnack(context, 'Invitation copiée dans le presse-papiers');
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        OnMajorelleIconButton(
                          icon: Icons.content_copy_rounded,
                          tooltip: 'Copier le code seul',
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: d.codeInvitation));
                            showSnack(context, 'Code copié : ${d.codeInvitation}');
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    QrBox(data: d.codeInvitation, size: 112),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Ou faites scanner', style: context.text.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            '« Rejoindre une daret », puis l’icône de scan en haut de l’écran.',
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              MenuRow(
                leading: MiniDial.open(total: d.nombreMembres, registered: d.membresInscrits),
                title: '${d.membresInscrits} sur ${d.nombreMembres} inscrits',
                subtitle: 'Acceptez les demandes depuis la daret',
                onTap: () => context.pushReplacement('/darets/${d.id}'),
              ),
              const SizedBox(height: 8),
              Center(
                child: LinkButton(
                  label: 'Voir le détail de la daret',
                  fontSize: 14,
                  onPressed: () => context.pushReplacement('/darets/${d.id}'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
