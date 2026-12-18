import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../shared/widgets.dart';
import '../home/home_screen.dart';
import 'darets_repository.dart';
import 'models.dart';

/// Écran 17 : Modifier ou annuler une daret (F-07).
class EditDaretScreen extends ConsumerStatefulWidget {
  final int daretId;
  const EditDaretScreen({super.key, required this.daretId});

  @override
  ConsumerState<EditDaretScreen> createState() => _EditDaretScreenState();
}

class _EditDaretScreenState extends ConsumerState<EditDaretScreen> {
  final _form = GlobalKey<FormState>();
  final _nom = TextEditingController();
  final _montant = TextEditingController();
  final _membres = TextEditingController();
  int _periodIndex = 2;
  DateTime _dateDebut = DateTime.now().add(const Duration(days: 1));
  bool _initialized = false;
  bool _saving = false;

  static const _periodCodes = ['HEBDOMADAIRE', 'QUINZAINE', 'MENSUELLE'];
  static const _periodLabels = ['Semaine', 'Quinzaine', 'Mois'];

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

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final ok = await runAction(
      context,
      () => ref.read(repoProvider).updateDaret(
            widget.daretId,
            nom: _nom.text.trim(),
            montant: double.parse(_montant.text.trim()),
            periodicite: _periodCodes[_periodIndex],
            nombreMembres: int.parse(_membres.text.trim()),
            dateDebut: _dateDebut,
          ),
      success: 'Daret mise à jour',
    );
    if (mounted) setState(() => _saving = false);
    if (ok && mounted) {
      ref.invalidate(daretProvider(widget.daretId));
      ref.invalidate(homeDaretsProvider);
      context.pop();
    }
  }

  Future<void> _cancelDaret() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Annuler la daret ?'),
        content: const Text('Les membres seront prévenus. Cette action est définitive.'),
        actions: [
          TextButton(onPressed: () => c.pop(false), child: const Text('Retour')),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: context.colors.danger),
            onPressed: () => c.pop(true),
            child: const Text('Annuler la daret'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    final ok = await runAction(
      context,
      () => ref.read(repoProvider).cancelDaret(widget.daretId),
      success: 'Daret annulée',
    );
    if (ok && mounted) {
      ref.invalidate(homeDaretsProvider);
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(daretProvider(widget.daretId));
    return Scaffold(
      appBar: AppBar(title: const Text('Modifier la daret')),
      body: AsyncView<Daret>(
        value: async,
        onRetry: () => ref.invalidate(daretProvider(widget.daretId)),
        data: (d) {
          if (!_initialized) {
            _nom.text = d.nom;
            _montant.text = d.montant.toStringAsFixed(0);
            _membres.text = '${d.nombreMembres}';
            _periodIndex = _periodCodes.indexOf(d.periodicite).clamp(0, 2);
            _dateDebut = d.dateDebut;
            _initialized = true;
          }
          return Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: context.colors.saffronSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "Modifiable tant que la daret n'a pas démarré.",
                    style: TextStyle(color: context.colors.saffronSoftText, fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Nom de la daret',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.colors.textMuted)),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _nom,
                  validator: (v) => (v == null || v.trim().length < 2) ? 'Nom requis' : null,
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
                            keyboardType: TextInputType.number,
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
                          Text('Membres',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.colors.textMuted)),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _membres,
                            keyboardType: TextInputType.number,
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
                Text('Date de début',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.colors.textMuted)),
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
                const SizedBox(height: 22),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Enregistrement...' : 'Enregistrer'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.colors.danger,
                    side: BorderSide(color: context.colors.danger),
                  ),
                  onPressed: _cancelDaret,
                  child: const Text('Annuler la daret'),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text('Les membres seront prévenus.', style: TextStyle(fontSize: 12, color: context.colors.textMuted)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
