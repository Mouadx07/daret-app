import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../shared/widgets.dart';
import '../../shared/zellige_header.dart';
import 'auth_controller.dart';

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
  bool _hidden = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    await runAction(context, () => ref.read(authControllerProvider.notifier).login(_email.text, _password.text));
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            ZelligeHeader(
              padding: const EdgeInsets.fromLTRB(24, 36, 24, 36),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: context.colors.saffron,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'D',
                      style: TextStyle(
                        fontFamily: AppFonts.display,
                        color: context.colors.onSaffron,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Daret',
                    style: context.text.headlineMedium!.copyWith(color: context.colors.onMajorelle),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Votre daret, claire et partagée',
                    style: TextStyle(color: context.colors.onMajorelle.withValues(alpha: 0.88), fontSize: 13),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('E-mail', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.colors.textMuted)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(hintText: 'amine@exemple.ma'),
                        validator: (v) => (v == null || !v.contains('@')) ? 'E-mail invalide' : null,
                      ),
                      const SizedBox(height: 16),
                      Text('Mot de passe',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.colors.textMuted)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _password,
                        obscureText: _hidden,
                        decoration: InputDecoration(
                          hintText: '••••••••',
                          suffixIcon: TextButton(
                            onPressed: () => setState(() => _hidden = !_hidden),
                            child: Text(
                              _hidden ? 'Afficher' : 'Masquer',
                              style: TextStyle(fontSize: 12, color: context.colors.accentText, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        validator: (v) => (v == null || v.isEmpty) ? 'Mot de passe obligatoire' : null,
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: _loading ? null : _submit,
                        child: _loading
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: context.colors.onMajorelle),
                              )
                            : const Text('Se connecter'),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Pas encore de compte ? ', style: TextStyle(fontSize: 13, color: context.colors.textMuted)),
                          GestureDetector(
                            onTap: () => context.go('/register'),
                            child: Text(
                              'Créer un compte',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: context.colors.accentText),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
