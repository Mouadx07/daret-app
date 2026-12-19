import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../shared/amount_text.dart';
import '../../shared/buttons.dart';
import '../../shared/form_fields.dart';
import '../../shared/pinned_layout.dart';
import '../../shared/screen_header.dart';
import '../../shared/widgets.dart';
import '../../shared/zellige_motif.dart';

/// Valeurs saisies dans le formulaire de daret (création et modification).
class DaretFormValues {
  final String nom;
  final double montant;
  final String periodicite;
  final int nombreMembres;
  final DateTime dateDebut;

  const DaretFormValues({
    required this.nom,
    required this.montant,
    required this.periodicite,
    required this.nombreMembres,
    required this.dateDebut,
  });
}

const _periodCodes = ['HEBDOMADAIRE', 'QUINZAINE', 'MENSUELLE'];
const _periodLabels = ['Semaine', 'Quinzaine', 'Mois'];

/// Date du tour `k` (0 pour le premier), comme côté serveur.
DateTime roundDate(DateTime debut, String periodicite, int k) => switch (periodicite) {
      'HEBDOMADAIRE' => debut.add(Duration(days: 7 * k)),
      'QUINZAINE' => debut.add(Duration(days: 14 * k)),
      _ => DateTime(debut.year, debut.month + k, debut.day),
    };

/// Formulaire groupé avec carte d'aperçu en direct (cagnotte et calendrier).
/// Partagé par la création et la modification d'une daret.
class DaretForm extends StatefulWidget {
  final String title;
  final DaretFormValues? initial;
  final String submitLabel;
  final String submitSubtitle;

  /// Enregistre ; les erreurs sont affichées par l'écran appelant.
  final Future<void> Function(DaretFormValues values) onSubmit;

  /// Bandeau affiché au-dessus des champs (ex. « Modifiable tant que… »).
  final Widget? notice;

  /// Contenu sous le formulaire (ex. lien d'annulation).
  final Widget? footer;

  const DaretForm({
    super.key,
    required this.title,
    required this.submitLabel,
    required this.submitSubtitle,
    required this.onSubmit,
    this.initial,
    this.notice,
    this.footer,
  });

  @override
  State<DaretForm> createState() => _DaretFormState();
}

class _DaretFormState extends State<DaretForm> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nom;
  late final TextEditingController _montant;
  late final TextEditingController _membres;
  late int _periodIndex;
  late DateTime _dateDebut;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    _nom = TextEditingController(text: i?.nom ?? '');
    _montant = TextEditingController(text: i == null ? '500' : i.montant.toStringAsFixed(0));
    _membres = TextEditingController(text: i == null ? '8' : '${i.nombreMembres}');
    _periodIndex = i == null ? 2 : _periodCodes.indexOf(i.periodicite).clamp(0, 2);
    _dateDebut = i?.dateDebut ?? DateTime.now().add(const Duration(days: 1));
    for (final c in [_nom, _montant, _membres]) {
      c.addListener(() => setState(() {}));
    }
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
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateDebut.isBefore(today) ? today : _dateDebut,
      firstDate: today,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _dateDebut = picked);
  }

  Future<void> _submit() async {
    if (_loading || !_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await widget.onSubmit(DaretFormValues(
        nom: _nom.text.trim(),
        montant: double.parse(_montant.text.trim()),
        periodicite: _periodCodes[_periodIndex],
        nombreMembres: int.parse(_membres.text.trim()),
        dateDebut: _dateDebut,
      ));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final montant = double.tryParse(_montant.text.trim()) ?? 0;
    final membres = int.tryParse(_membres.text.trim()) ?? 0;
    final digitsOnly = [FilteringTextInputFormatter.digitsOnly];

    return Scaffold(
      body: Form(
        key: _form,
        child: PinnedBottomLayout(
          items: [
            ScreenHeader(title: widget.title),
            const SizedBox(height: 16),
            _PreviewCard(
              nom: _nom.text.trim(),
              montant: montant,
              membres: membres,
              periodicite: _periodCodes[_periodIndex],
              dateDebut: _dateDebut,
            ),
            if (widget.notice != null) ...[const SizedBox(height: 12), widget.notice!],
            const SizedBox(height: 26),
            FormSection(
              title: 'Informations',
              children: [
                LabeledField(
                  label: 'Nom de la daret',
                  child: TextFormField(
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    controller: _nom,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'Famille Nabil',
                      prefixIcon: Icon(Icons.groups_outlined, size: 20),
                    ),
                    validator: (v) => (v == null || v.trim().length < 2) ? 'Nom requis (2 caractères min.)' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),
            FormSection(
              title: 'Cotisation',
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: LabeledField(
                        label: 'Montant',
                        hint: 'MAD',
                        child: TextFormField(
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          controller: _montant,
                          keyboardType: TextInputType.number,
                          inputFormatters: digitsOnly,
                          textInputAction: TextInputAction.next,
                          style: const TextStyle(fontFeatures: AppFonts.tabular),
                          decoration: const InputDecoration(hintText: '500'),
                          validator: (v) {
                            final val = double.tryParse(v?.trim() ?? '');
                            return (val == null || val < 50 || val > 10000) ? '50 à 10 000' : null;
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: LabeledField(
                        label: 'Membres',
                        hint: '3 à 20',
                        child: TextFormField(
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          controller: _membres,
                          keyboardType: TextInputType.number,
                          inputFormatters: digitsOnly,
                          style: const TextStyle(fontFeatures: AppFonts.tabular),
                          decoration: const InputDecoration(hintText: '8'),
                          validator: (v) {
                            final val = int.tryParse(v?.trim() ?? '');
                            return (val == null || val < 3 || val > 20) ? '3 à 20' : null;
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  "Chacun verse le même montant à chaque tour. Pas d'intérêt, pas de frais.",
                  style: context.text.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 26),
            FormSection(
              title: 'Calendrier',
              children: [
                LabeledField(
                  label: 'Un tour par',
                  child: SegmentedToggle(
                    labels: _periodLabels,
                    index: _periodIndex,
                    onChanged: (i) => setState(() => _periodIndex = i),
                  ),
                ),
                LabeledField(
                  label: 'Premier tour',
                  child: InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(16),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.event_outlined, size: 20),
                        suffixIcon: Icon(Icons.expand_more_rounded, size: 20),
                      ),
                      child: Text(formatLongDate(_dateDebut), style: context.text.bodyMedium),
                    ),
                  ),
                ),
              ],
            ),
            if (widget.footer != null) ...[const SizedBox(height: 18), widget.footer!],
          ],
          bottom: ActionButton(
            label: widget.submitLabel,
            subtitle: widget.submitSubtitle,
            loading: _loading,
            onPressed: _submit,
          ),
        ),
      ),
    );
  }
}

/// Carte majorelle d'aperçu : cagnotte = montant × membres, puis calendrier.
class _PreviewCard extends StatelessWidget {
  final String nom;
  final double montant;
  final int membres;
  final String periodicite;
  final DateTime dateDebut;

  const _PreviewCard({
    required this.nom,
    required this.montant,
    required this.membres,
    required this.periodicite,
    required this.dateDebut,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final soft = c.onMajorelle.withValues(alpha: 0.82);
    final valid = montant > 0 && membres > 0;
    final last = roundDate(dateDebut, periodicite, membres > 0 ? membres - 1 : 0);
    String date(DateTime d) => '${formatDayMonth(d)} ${d.year}';

    return Semantics(
      container: true,
      label: 'Aperçu',
      child: HeroCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: MicroLabel('Aperçu', color: c.onMajorelle.withValues(alpha: 0.72))),
                if (membres > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: c.onMajorelle.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$membres tours',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: c.onMajorelle,
                          fontFeatures: AppFonts.tabular),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              nom.isEmpty ? 'Votre daret' : nom,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleLarge!.copyWith(color: c.onMajorelle),
            ),
            const SizedBox(height: 14),
            Text('Cagnotte par tour', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: soft)),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: AmountText.hero(valid ? montant * membres : 0, color: c.onMajorelle, currencyColor: soft),
            ),
            const SizedBox(height: 8),
            Text(
              valid ? '${formatMad(montant)} × $membres membres' : 'Saisissez le montant et le nombre de membres',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: soft, fontFeatures: AppFonts.tabular),
            ),
            const SizedBox(height: 18),
            Container(height: 1, color: c.onMajorelle.withValues(alpha: 0.18)),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: _PreviewFact(label: 'Premier tour', value: date(dateDebut))),
                Expanded(child: _PreviewFact(label: 'Dernier tour', value: date(last))),
                Expanded(child: _PreviewFact(label: 'Rythme', value: periodiciteLabel(periodicite))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewFact extends StatelessWidget {
  final String label;
  final String value;
  const _PreviewFact({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
                TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: c.onMajorelle.withValues(alpha: 0.72))),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
              fontSize: 13.5, fontWeight: FontWeight.w800, color: c.onMajorelle, fontFeatures: AppFonts.tabular),
        ),
      ],
    );
  }
}
