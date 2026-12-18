import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../shared/widgets.dart';
import '../home/home_screen.dart';
import 'darets_repository.dart';

class JoinDaretScreen extends ConsumerStatefulWidget {
  const JoinDaretScreen({super.key});

  @override
  ConsumerState<JoinDaretScreen> createState() => _JoinDaretScreenState();
}

class _JoinDaretScreenState extends ConsumerState<JoinDaretScreen> {
  final _code = TextEditingController(text: 'DRT-');
  bool _loading = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _code.text.trim().toUpperCase();
    if (code.length < 5) {
      showSnack(context, 'Saisissez un code valide');
      return;
    }
    setState(() => _loading = true);
    final ok = await runAction(
      context,
      () => ref.read(repoProvider).join(code),
      success: 'Demande envoyée. En attente de validation.',
    );
    if (mounted) setState(() => _loading = false);
    if (ok) {
      ref.invalidate(homeDaretsProvider);
      if (mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rejoindre une daret')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            "Saisissez le code reçu de l'organisateur.",
            style: TextStyle(fontSize: 14, color: context.colors.textMuted),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _code,
            textCapitalization: TextCapitalization.characters,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 4, color: context.colors.accentText),
            decoration: const InputDecoration(
              hintText: 'DRT-4K9X',
              contentPadding: EdgeInsets.symmetric(vertical: 18, horizontal: 16),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _loading ? null : _submit,
            child: Text(_loading ? 'Envoi...' : 'Rejoindre'),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.colors.saffronSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              "L'organisateur doit accepter votre demande avant le démarrage.",
              style: TextStyle(color: context.colors.saffronSoftText, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
