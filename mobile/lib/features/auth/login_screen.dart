import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../shared/buttons.dart';
import '../../shared/form_fields.dart';
import '../../shared/widgets.dart';
import 'auth_controller.dart';
import 'auth_hero.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading || !_form.currentState!.validate()) return;
    setState(() => _loading = true);
    await runAction(context, () => ref.read(authControllerProvider.notifier).login(_email.text, _password.text));
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      children: [
        const AuthHero(
          eyebrow: 'Épargne collective',
          title: 'Daret',
          message: 'Votre tontine, claire et partagée : chacun cotise, chacun reçoit à son tour.',
        ),
        const SizedBox(height: 26),
        Semantics(header: true, child: Text('Connexion', style: context.text.titleLarge)),
        const SizedBox(height: 4),
        Text('Heureux de vous revoir.', style: context.text.bodySmall),
        const SizedBox(height: 16),
        AutofillGroup(
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LabeledField(
                  label: 'E-mail',
                  child: TextFormField(
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(
                      hintText: 'amine@exemple.ma',
                      prefixIcon: Icon(Icons.alternate_email_rounded, size: 20),
                    ),
                    validator: validateEmail,
                  ),
                ),
                const SizedBox(height: 14),
                LabeledField(
                  label: 'Mot de passe',
                  child: PasswordField(
                    controller: _password,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    onSubmitted: (_) => _submit(),
                    validator: (v) => (v == null || v.isEmpty) ? 'Le mot de passe est obligatoire' : null,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        ActionButton(
          label: 'Se connecter',
          subtitle: 'Accédez à vos darets',
          loading: _loading,
          onPressed: _submit,
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Pas encore de compte ?', style: context.text.bodySmall!.copyWith(fontSize: 13)),
            LinkButton(label: 'Créer un compte', onPressed: () => context.go('/register')),
          ],
        ),
      ],
    );
  }
}
