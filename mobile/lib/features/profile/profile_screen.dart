import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/settings_controller.dart';
import '../../core/theme.dart';
import '../../shared/app_card.dart';
import '../../shared/buttons.dart';
import '../../shared/form_fields.dart';
import '../../shared/score_ring.dart';
import '../../shared/screen_header.dart';
import '../../shared/status.dart';
import '../../shared/widgets.dart';
import '../../shared/zellige_motif.dart';
import '../auth/auth_controller.dart';
import '../darets/pay_screen.dart';

const _themeModes = [ThemeMode.system, ThemeMode.light, ThemeMode.dark];

/// Profil et paramètres : identité, score, apparence, mot de passe, déconnexion (F-03 à F-05).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _openSheet(BuildContext context, Widget sheet) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        // Au-dessus de la barre de navigation.
        useRootNavigator: true,
        builder: (_) => sheet,
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final settings = ref.watch(settingsProvider);
    if (user == null) return const Scaffold(body: SizedBox.shrink());
    final top = MediaQuery.paddingOf(context).top + 16;
    final level = scoreLevel(user.score);

    Widget group(String title) => Padding(
          padding: const EdgeInsets.fromLTRB(4, 26, 4, 10),
          child: MicroLabel(title),
        );

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, top, 16, 24),
        children: [
          const Padding(padding: EdgeInsets.only(left: 4), child: PageTitle(title: 'Profil')),
          const SizedBox(height: 18),
          _IdentityCard(user: user),
          const SizedBox(height: 10),
          MenuRow(
            leading: ScoreRing(score: user.score, size: 48, stroke: 5, showMax: false),
            title: 'Score de fiabilité ${user.score.toStringAsFixed(0)}/100',
            subtitle: '${level.label} · voir le tableau de bord',
            onTap: () => context.go('/dashboard'),
          ),
          group('Compte'),
          MenuRow(
            leading: const ToneIcon(Icons.person_outline_rounded),
            title: 'Modifier mon profil',
            subtitle: user.telephone?.isNotEmpty == true ? user.telephone : 'Nom et téléphone',
            onTap: () => _openSheet(context, _EditProfileSheet(user: user)),
          ),
          const SizedBox(height: 8),
          MenuRow(
            leading: const ToneIcon(Icons.lock_outline_rounded),
            title: 'Changer le mot de passe',
            subtitle: '8 caractères minimum',
            onTap: () => _openSheet(context, const _PasswordSheet()),
          ),
          group('Préférences'),
          AppCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const ToneIcon(Icons.contrast_rounded),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Apparence', style: context.text.titleSmall),
                          const SizedBox(height: 2),
                          Text('Système suit le réglage du téléphone', style: context.text.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SegmentedToggle(
                  labels: const ['Système', 'Clair', 'Sombre'],
                  index: _themeModes.indexOf(settings.themeMode).clamp(0, 2),
                  onChanged: (i) => ref.read(settingsProvider.notifier).setThemeMode(_themeModes[i]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const MenuRow(
            leading: ToneIcon(Icons.notifications_none_rounded),
            title: 'Rappels de cotisation',
            subtitle: 'J-3, J-1 et le jour de l’échéance',
            trailing: StatusPill(label: 'Activés', tone: PillTone.success),
          ),
          if (user.isAdmin) ...[
            group('Administration'),
            MenuRow(
              leading: const ToneIcon(Icons.admin_panel_settings_outlined),
              title: 'Espace administration',
              subtitle: 'Comptes, darets et litiges',
              onTap: () => context.push('/admin'),
            ),
          ],
          group('Démonstration'),
          MenuRow(
            leading: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: context.colors.saffronSoft, shape: BoxShape.circle),
              child: ZelligeStar(size: 24, holeColor: context.colors.saffronSoft),
            ),
            title: 'Fenêtre « C’est votre tour »',
            subtitle: 'Aperçu avec des valeurs d’exemple',
            onTap: () => showYourTurnDialog(
              context,
              firstName: firstNameOf(user.nom),
              daretName: 'Famille Nabil',
              cycleNumero: 3,
              cagnotte: 4000,
              membersCount: 8,
              paidCount: 7,
              onViewDetail: () {},
            ),
          ),
          const SizedBox(height: 8),
          MenuRow(
            leading: const ToneIcon(Icons.schedule_rounded, tone: PillTone.danger),
            title: 'Écran « Paiement en retard »',
            subtitle: 'Simulation, aucun paiement enregistré',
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
          const SizedBox(height: 26),
          Center(
            child: LinkButton.danger(
              label: 'Se déconnecter',
              onPressed: () => ref.read(authControllerProvider.notifier).logout(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Carte majorelle d'identité : initiales, nom, e-mail, rôle.
class _IdentityCard extends StatelessWidget {
  final UserModel user;
  const _IdentityCard({required this.user});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return HeroCard(
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.onMajorelle.withValues(alpha: 0.16),
              shape: BoxShape.circle,
              border: Border.all(color: c.onMajorelle.withValues(alpha: 0.35)),
            ),
            child: Text(
              initialsOf(user.nom),
              style: TextStyle(
                  fontFamily: AppFonts.display, fontSize: 22, fontWeight: FontWeight.w800, color: c.onMajorelle),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.nom,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleLarge!.copyWith(color: c.onMajorelle),
                ),
                const SizedBox(height: 2),
                Text(
                  user.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w500, color: c.onMajorelle.withValues(alpha: 0.82)),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: c.onMajorelle.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    user.isAdmin ? 'Administrateur' : 'Membre',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: c.onMajorelle),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Mise en page commune des feuilles : titre, champs, action principale.
class _SheetForm extends StatelessWidget {
  final String title;
  final GlobalKey<FormState> formKey;
  final List<Widget> fields;
  final Widget action;
  const _SheetForm({required this.title, required this.formKey, required this.fields, required this.action});

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 24 + bottom),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 16),
                child: Text(title, style: context.text.titleLarge),
              ),
              for (final f in fields) ...[f, const SizedBox(height: 14)],
              const SizedBox(height: 8),
              action,
            ],
          ),
        ),
      ),
    );
  }
}

class _EditProfileSheet extends ConsumerStatefulWidget {
  final UserModel user;
  const _EditProfileSheet({required this.user});

  @override
  ConsumerState<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends ConsumerState<_EditProfileSheet> {
  final _form = GlobalKey<FormState>();
  late final _nom = TextEditingController(text: widget.user.nom);
  late final _tel = TextEditingController(text: widget.user.telephone ?? '');
  bool _loading = false;

  @override
  void dispose() {
    _nom.dispose();
    _tel.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_loading || !_form.currentState!.validate()) return;
    setState(() => _loading = true);
    final ok = await runAction(
      context,
      () => ref.read(authControllerProvider.notifier).updateProfile(_nom.text, _tel.text),
      success: 'Profil mis à jour',
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => _SheetForm(
        title: 'Modifier mon profil',
        formKey: _form,
        fields: [
          LabeledField(
            label: 'Nom complet',
            child: TextFormField(
              autovalidateMode: AutovalidateMode.onUserInteraction,
              controller: _nom,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(prefixIcon: Icon(Icons.person_outline_rounded, size: 20)),
              validator: (v) => (v == null || v.trim().length < 2) ? 'Le nom est obligatoire' : null,
            ),
          ),
          LabeledField(
            label: 'Téléphone',
            hint: 'facultatif',
            child: TextFormField(
              autovalidateMode: AutovalidateMode.onUserInteraction,
              controller: _tel,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                hintText: '+212 6 00 00 00 00',
                prefixIcon: Icon(Icons.phone_outlined, size: 20),
              ),
            ),
          ),
        ],
        action: ActionButton(
            label: 'Enregistrer',
            subtitle: 'Visible par les membres de vos darets',
            loading: _loading,
            onPressed: _save),
      );
}

class _PasswordSheet extends ConsumerStatefulWidget {
  const _PasswordSheet();

  @override
  ConsumerState<_PasswordSheet> createState() => _PasswordSheetState();
}

class _PasswordSheetState extends ConsumerState<_PasswordSheet> {
  final _form = GlobalKey<FormState>();
  final _old = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_loading || !_form.currentState!.validate()) return;
    setState(() => _loading = true);
    final ok = await runAction(
      context,
      () => ref.read(authControllerProvider.notifier).changePassword(_old.text, _new.text),
      success: 'Mot de passe modifié',
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => _SheetForm(
        title: 'Changer le mot de passe',
        formKey: _form,
        fields: [
          LabeledField(
            label: 'Mot de passe actuel',
            child: PasswordField(
              controller: _old,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.password],
              validator: (v) => (v == null || v.isEmpty) ? 'Saisissez votre mot de passe actuel' : null,
            ),
          ),
          LabeledField(
            label: 'Nouveau mot de passe',
            child: PasswordField(
              controller: _new,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              validator: (v) => (v == null || v.length < 8) ? '8 caractères minimum' : null,
            ),
          ),
          LabeledField(
            label: 'Confirmer',
            child: PasswordField(
              controller: _confirm,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              validator: (v) => v != _new.text ? 'Les mots de passe ne correspondent pas' : null,
            ),
          ),
        ],
        action: ActionButton(
            label: 'Changer le mot de passe',
            subtitle: 'Prend effet immédiatement',
            loading: _loading,
            onPressed: _save),
      );
}
