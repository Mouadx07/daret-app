import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n.dart';
import '../../core/settings_controller.dart';
import '../../core/theme.dart';
import '../../shared/widgets.dart';
import '../../shared/zellige_header.dart';
import '../auth/auth_controller.dart';
import '../darets/pay_screen.dart';

/// Écran 11 : Profil et paramètres (F-03 à F-05).
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  Future<void> _editProfileDialog(UserModel user) async {
    final nomCtrl = TextEditingController(text: user.nom);
    final telCtrl = TextEditingController(text: user.telephone ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Modifier mon profil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nomCtrl, decoration: const InputDecoration(labelText: 'Nom complet')),
            const SizedBox(height: 12),
            TextField(
              controller: telCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Téléphone'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => c.pop(false), child: const Text('Annuler')),
          FilledButton(onPressed: () => c.pop(true), child: const Text('Enregistrer')),
        ],
      ),
    );
    if (ok == true && mounted) {
      await runAction(
        context,
        () => ref.read(authControllerProvider.notifier).updateProfile(nomCtrl.text, telCtrl.text),
        success: 'Profil mis à jour',
      );
    }
    nomCtrl.dispose();
    telCtrl.dispose();
  }

  Future<void> _changePasswordDialog() async {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Changer le mot de passe'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldCtrl,
              obscureText: true,
              decoration: const InputDecoration(hintText: 'Ancien mot de passe'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: newCtrl,
              obscureText: true,
              decoration: const InputDecoration(hintText: 'Nouveau mot de passe (8 car. min.)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => c.pop(false), child: const Text('Annuler')),
          FilledButton(onPressed: () => c.pop(true), child: const Text('Valider')),
        ],
      ),
    );
    if (ok == true && mounted) {
      await runAction(
        context,
        () => ref.read(authControllerProvider.notifier).changePassword(oldCtrl.text, newCtrl.text),
        success: 'Mot de passe modifié',
      );
    }
    oldCtrl.dispose();
    newCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    final settings = ref.watch(settingsProvider);
    if (user == null) return const Scaffold(body: SizedBox.shrink());

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          ZelligeHeader(
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 28),
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
            child: Column(
              children: [
                InitialsAvatar(
                  name: user.nom,
                  radius: 34,
                  backgroundColor: kSaffron,
                  textColor: Colors.white,
                ),
                const SizedBox(height: 12),
                Text(
                  user.nom,
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  '${user.isAdmin ? 'Administrateur' : 'Membre'} · score ${user.score.toStringAsFixed(0)}',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13),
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
                  child: ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: Text(tr(context, 'Modifier mon profil', 'تعديل الملف الشخصي'),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    trailing: const Icon(Icons.chevron_right, color: kTextMuted),
                    onTap: () => _editProfileDialog(user),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.lock_outline),
                    title: Text(tr(context, 'Changer le mot de passe', 'تغيير كلمة المرور'),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    trailing: const Icon(Icons.chevron_right, color: kTextMuted),
                    onTap: _changePasswordDialog,
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.notifications_outlined),
                    title: Text(tr(context, 'Rappels J-3, J-1, jour J', 'تذكيرات قبل الموعد'),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    trailing: StatusChip(label: tr(context, 'Activés', 'مفعلة'), color: kEmerald),
                  ),
                ),
                Card(
                  child: SwitchListTile(
                    secondary: const Icon(Icons.dark_mode_outlined),
                    title: Text(tr(context, 'Mode sombre', 'الوضع الداكن'),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    value: settings.isDark,
                    onChanged: (v) => ref.read(settingsProvider.notifier).toggleDark(v),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.translate_outlined),
                    title: const Text('Langue / اللغة', style: TextStyle(fontWeight: FontWeight.w600)),
                    trailing: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'fr', label: Text('FR')),
                        ButtonSegment(value: 'ar', label: Text('AR')),
                      ],
                      selected: {settings.locale.languageCode},
                      onSelectionChanged: (s) => ref.read(settingsProvider.notifier).setLocale(s.first),
                    ),
                  ),
                ),
                if (user.isAdmin)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.admin_panel_settings_outlined, color: kPrimary),
                      title: Text(tr(context, 'Espace administration', 'فضاء الإدارة'),
                          style: const TextStyle(fontWeight: FontWeight.w700, color: kPrimary)),
                      trailing: const Icon(Icons.chevron_right, color: kPrimary),
                      onTap: () => context.push('/admin'),
                    ),
                  ),
                Card(
                  child: ExpansionTile(
                    leading: const Icon(Icons.slideshow_outlined, color: kSaffronText),
                    title: Text(tr(context, 'Aperçu Démo Jury', 'معاينة العرض التقديمي'),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    children: [
                      ListTile(
                        leading: const Icon(Icons.account_balance_wallet_outlined, color: kPrimary),
                        title: const Text('Modal « C\'est votre tour »'),
                        onTap: () => showYourTurnDialog(
                          context,
                          firstName: user.nom.split(' ').first,
                          daretName: 'Famille Nabil',
                          cycleNumero: 3,
                          cagnotte: 4000,
                          membersCount: 8,
                          paidCount: 7,
                          onViewDetail: () {},
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.warning_amber_rounded, color: kDanger),
                        title: const Text('Écran « Paiement en retard »'),
                        onTap: () => context.push(
                          '/pay',
                          extra: PayArgs(
                            cycleId: 0,
                            daretId: 0,
                            daretNom: 'Famille Nabil',
                            montant: 500,
                            dateEcheance: DateTime.now().subtract(const Duration(days: 4)),
                            statut: 'EN_RETARD',
                            currentScore: user.score,
                            isDemo: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kDanger,
                    side: const BorderSide(color: kDanger),
                  ),
                  onPressed: () => ref.read(authControllerProvider.notifier).logout(),
                  child: Text(tr(context, 'Se déconnecter', 'تسجيل الخروج')),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
