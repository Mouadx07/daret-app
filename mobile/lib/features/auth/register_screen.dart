import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../shared/widgets.dart';
import 'auth_controller.dart';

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
  bool _hidden = true;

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
  bool get _hasUpperAndDigit =>
      RegExp(r'[A-Z]').hasMatch(_password.text) && RegExp(r'[0-9]').hasMatch(_password.text);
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

  Color get _strengthColor => switch (_strength) {
        0 => context.colors.border,
        1 || 2 => context.colors.danger,
        3 => context.colors.saffron,
        _ => context.colors.success,
      };

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    await runAction(
      context,
      () => ref.read(authControllerProvider.notifier).register(_nom.text, _email.text, _password.text, _tel.text),
    );
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final emailValid = _email.text.contains('@') && _email.text.contains('.');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Créer un compte'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go('/login')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Nom complet', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.colors.textMuted)),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _nom,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(hintText: 'Mohamed Amine Nabil'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Nom obligatoire' : null,
                ),
                const SizedBox(height: 14),
                Text('E-mail', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.colors.textMuted)),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    hintText: 'amine@exemple.ma',
                    suffixIcon: emailValid ? Icon(Icons.check, color: context.colors.success, size: 20) : null,
                  ),
                  validator: (v) => (v == null || !v.contains('@')) ? 'E-mail invalide' : null,
                ),
                const SizedBox(height: 14),
                Text('Téléphone (facultatif)',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.colors.textMuted)),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _tel,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(hintText: '+212 6 00 00 00 00'),
                ),
                const SizedBox(height: 14),
                Text('Mot de passe', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.colors.textMuted)),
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
                  validator: (v) => (v == null || v.length < 8) ? '8 caractères minimum' : null,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (var i = 1; i <= 4; i++)
                      Expanded(
                        child: Container(
                          height: 4,
                          margin: EdgeInsets.only(right: i < 4 ? 6 : 0),
                          decoration: BoxDecoration(
                            color: _strength >= i ? _strengthColor : context.colors.border,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(_strengthLabel, style: TextStyle(fontSize: 12, color: context.colors.textMuted)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: context.colors.border),
                  ),
                  child: Column(
                    children: [
                      _RuleRow(ok: _hasMinLen, text: '8 caractères minimum'),
                      const SizedBox(height: 6),
                      _RuleRow(ok: _hasUpperAndDigit, text: 'Une majuscule et un chiffre'),
                      const SizedBox(height: 6),
                      _RuleRow(ok: _hasSymbol, text: 'Un symbole (@, #, !)'),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text('Confirmer le mot de passe',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.colors.textMuted)),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _confirm,
                  obscureText: true,
                  decoration: const InputDecoration(hintText: '••••••••'),
                  validator: (v) => v != _password.text ? 'Les mots de passe ne correspondent pas' : null,
                ),
                const SizedBox(height: 22),
                FilledButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: context.colors.onMajorelle),
                        )
                      : const Text('Créer mon compte'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  final bool ok;
  final String text;
  const _RuleRow({required this.ok, required this.text});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(ok ? Icons.check : Icons.radio_button_unchecked, size: 16, color: ok ? context.colors.success : context.colors.textMuted),
          const SizedBox(width: 8),
          Text(text, style: TextStyle(fontSize: 12, color: ok ? context.colors.success : context.colors.textMuted, fontWeight: FontWeight.w500)),
        ],
      );
}
