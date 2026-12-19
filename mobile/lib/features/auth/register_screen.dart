import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../shared/buttons.dart';
import '../../shared/form_fields.dart';
import '../../shared/screen_header.dart';
import '../../shared/widgets.dart';
import 'auth_controller.dart';
import 'auth_hero.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _nom = TextEditingController();
  final _email = TextEditingController();
  final _tel = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _email.addListener(() => setState(() {}));
    _password.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nom.dispose();
    _email.dispose();
    _tel.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool get _hasMinLen => _password.text.length >= 8;
  bool get _hasUpperAndDigit => RegExp(r'[A-Z]').hasMatch(_password.text) && RegExp(r'[0-9]').hasMatch(_password.text);
  bool get _hasSymbol => RegExp(r'[!@#$%^&*(),.?":{}|<>_\-]').hasMatch(_password.text);

  int get _strength {
    var s = 0;
    if (_hasMinLen) s += 2;
    if (_hasUpperAndDigit) s += 1;
    if (_hasSymbol) s += 1;
    return s;
  }

  String get _strengthLabel => switch (_strength) {
        0 => 'Saisissez un mot de passe',
        1 || 2 => 'Niveau faible : ajoutez majuscule et chiffre',
        3 => 'Niveau moyen : ajoutez un symbole',
        _ => 'Mot de passe robuste',
      };

  Color _strengthColor(AppColors c) => switch (_strength) {
        0 => c.track,
        1 || 2 => c.danger,
        3 => c.saffron,
        _ => c.success,
      };

  Future<void> _submit() async {
    if (_loading || !_form.currentState!.validate()) return;
    setState(() => _loading = true);
    await runAction(
      context,
      () => ref.read(authControllerProvider.notifier).register(_nom.text, _email.text, _password.text, _tel.text),
    );
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final emailValid = validateEmail(_email.text) == null;
    return AuthLayout(
      children: [
        ScreenHeader(title: 'Inscription', onBack: () => context.go('/login')),
        const SizedBox(height: 16),
        const AuthHero(
          compact: true,
          eyebrow: 'Nouveau compte',
          title: 'Rejoignez Daret',
          message: 'Quelques informations suffisent pour créer ou rejoindre une daret.',
        ),
        const SizedBox(height: 26),
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FormSection(
                  title: 'Identité',
                  children: [
                    LabeledField(
                      label: 'Nom complet',
                      child: TextFormField(
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        controller: _nom,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        decoration: const InputDecoration(
                          hintText: 'Mohamed Amine Nabil',
                          prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                        ),
                        validator: (v) => (v == null || v.trim().length < 2) ? 'Le nom est obligatoire' : null,
                      ),
                    ),
                    LabeledField(
                      label: 'E-mail',
                      child: TextFormField(
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        decoration: InputDecoration(
                          hintText: 'amine@exemple.ma',
                          prefixIcon: const Icon(Icons.alternate_email_rounded, size: 20),
                          suffixIcon: emailValid ? Icon(Icons.check_rounded, color: c.success, size: 20) : null,
                        ),
                        validator: validateEmail,
                      ),
                    ),
                    LabeledField(
                      label: 'Téléphone',
                      hint: 'facultatif',
                      child: TextFormField(
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        controller: _tel,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.telephoneNumber],
                        decoration: const InputDecoration(
                          hintText: '+212 6 00 00 00 00',
                          prefixIcon: Icon(Icons.phone_outlined, size: 20),
                        ),
                        validator: (v) {
                          final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                          return digits.isNotEmpty && digits.length < 9 ? 'Numéro incomplet' : null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                FormSection(
                  title: 'Sécurité',
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LabeledField(
                          label: 'Mot de passe',
                          child: PasswordField(
                            controller: _password,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.newPassword],
                            validator: (v) => (v == null || v.length < 8) ? '8 caractères minimum' : null,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Semantics(
                          label: _strengthLabel,
                          excludeSemantics: true,
                          child: Row(
                            children: [
                              for (var i = 1; i <= 4; i++) ...[
                                if (i > 1) const SizedBox(width: 4),
                                Expanded(
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: _strength >= i ? _strengthColor(c) : c.track,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(_strengthLabel, style: context.text.bodySmall),
                        const SizedBox(height: 10),
                        _RuleRow(ok: _hasMinLen, text: '8 caractères minimum'),
                        const SizedBox(height: 6),
                        _RuleRow(ok: _hasUpperAndDigit, text: 'Une majuscule et un chiffre'),
                        const SizedBox(height: 6),
                        _RuleRow(ok: _hasSymbol, text: 'Un symbole (@, #, !)'),
                      ],
                    ),
                    LabeledField(
                      label: 'Confirmer le mot de passe',
                      child: PasswordField(
                        controller: _confirm,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        validator: (v) => v != _password.text ? 'Les mots de passe ne correspondent pas' : null,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        ActionButton(
          label: 'Créer mon compte',
          subtitle: 'Vous pourrez ensuite créer ou rejoindre une daret',
          loading: _loading,
          onPressed: _submit,
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Déjà un compte ?', style: context.text.bodySmall!.copyWith(fontSize: 13)),
            LinkButton(label: 'Se connecter', onPressed: () => context.go('/login')),
          ],
        ),
      ],
    );
  }
}

class _RuleRow extends StatelessWidget {
  final bool ok;
  final String text;
  const _RuleRow({required this.ok, required this.text});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = ok ? c.success : c.textMuted;
    return Row(
      children: [
        Icon(ok ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 16, color: color),
        const SizedBox(width: 8),
        Text(text, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: color)),
      ],
    );
  }
}
