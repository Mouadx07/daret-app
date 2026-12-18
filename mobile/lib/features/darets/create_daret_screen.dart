import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../shared/widgets.dart';
import '../home/home_screen.dart';
import 'darets_repository.dart';
import 'models.dart';

class CreateDaretScreen extends ConsumerStatefulWidget {
  const CreateDaretScreen({super.key});

  @override
  ConsumerState<CreateDaretScreen> createState() => _CreateDaretScreenState();
}

class _CreateDaretScreenState extends ConsumerState<CreateDaretScreen> {
  final _form = GlobalKey<FormState>();
  final _nom = TextEditingController();
  final _montant = TextEditingController(text: '500');
  final _membres = TextEditingController(text: '8');
  int _periodIndex = 2; // 0: Semaine, 1: Quinzaine, 2: Mois
  DateTime _dateDebut = DateTime.now().add(const Duration(days: 1));
  bool _loading = false;

  static const _periodCodes = ['HEBDOMADAIRE', 'QUINZAINE', 'MENSUELLE'];
  static const _periodLabels = ['Semaine', 'Quinzaine', 'Mois'];

  @override
  void initState() {
    super.initState();
    _montant.addListener(() => setState(() {}));
    _membres.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nom.dispose();
    _montant.dispose();
    _membres.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateDebut,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _dateDebut = picked);
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    Daret? created;
    final ok = await runAction(context, () async {
      created = await ref.read(repoProvider).createDaret(
            nom: _nom.text.trim(),
            montant: double.parse(_montant.text.trim()),
            periodicite: _periodCodes[_periodIndex],
            nombreMembres: int.parse(_membres.text.trim()),
            dateDebut: _dateDebut,
          );
    });
    if (mounted) setState(() => _loading = false);
    if (ok && created != null) {
      ref.invalidate(homeDaretsProvider);
      ref.invalidate(dashboardProvider);
      if (mounted) context.pushReplacement('/darets/share/${created!.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = double.tryParse(_montant.text.trim()) ?? 0;
    final n = int.tryParse(_membres.text.trim()) ?? 0;
    final cagnotte = m * n;

    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle daret')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Nom de la daret', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.colors.textMuted)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _nom,
              decoration: const InputDecoration(hintText: 'Famille Nabil'),
              validator: (v) => (v == null || v.trim().length < 2) ? 'Nom requis (2 caractères min.)' : null,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Cotisation (MAD)',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.colors.textMuted)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _montant,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(hintText: '500'),
                        validator: (v) {
                          final val = double.tryParse(v?.trim() ?? '');
                          return (val == null || val < 50 || val > 10000) ? '50 à 10 000' : null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Membres (3 à 20)',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.colors.textMuted)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _membres,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(hintText: '8'),
                        validator: (v) {
                          final val = int.tryParse(v?.trim() ?? '');
                          return (val == null || val < 3 || val > 20) ? '3 à 20' : null;
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Périodicité', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.colors.textMuted)),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 0; i < _periodLabels.length; i++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: i < 2 ? 8 : 0),
                      child: InkWell(
                        onTap: () => setState(() => _periodIndex = i),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _periodIndex == i ? context.colors.majorelle : context.colors.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: _periodIndex == i ? context.colors.majorelle : context.colors.border),
                          ),
                          child: Text(
                            _periodLabels[i],
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _periodIndex == i ? context.colors.onMajorelle : context.colors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Date de début', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.colors.textMuted)),
            const SizedBox(height: 6),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: InputDecoration(
                  suffixIcon: Icon(Icons.calendar_today_outlined, size: 18, color: context.colors.textMuted),
                ),
                child: Text(formatDate(_dateDebut)),
              ),
            ),
            const SizedBox(height: 18),
            // Calcul temps réel de la cagnotte (RG-04)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.colors.primarySoft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: context.colors.accentText.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cagnotte par tour (${m.toStringAsFixed(0)} × $n)',
                    style: TextStyle(fontSize: 12, color: context.colors.accentText, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatMad(cagnotte),
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: context.colors.accentText),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "Pas d'intérêt, pas de frais.",
                    style: TextStyle(fontSize: 12, color: context.colors.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: _loading ? null : _submit,
              child: Text(_loading ? 'Création...' : 'Créer la daret'),
            ),
          ],
        ),
      ),
    );
  }
}
