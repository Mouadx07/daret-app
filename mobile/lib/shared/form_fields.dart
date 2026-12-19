import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'screen_header.dart';

/// Libellé au-dessus d'un champ (12.5/700, atténué).
class FieldLabel extends StatelessWidget {
  final String text;
  final String? hint;
  const FieldLabel(this.text, {super.key, this.hint});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 2, bottom: 7),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: context.colors.textMuted),
              ),
            ),
            if (hint != null)
              Text(hint!,
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: context.colors.textFaint)),
          ],
        ),
      );
}

/// Champ précédé de son libellé.
class LabeledField extends StatelessWidget {
  final String label;
  final String? hint;
  final Widget child;
  const LabeledField({super.key, required this.label, required this.child, this.hint});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [FieldLabel(label, hint: hint), child],
      );
}

/// Groupe de champs : micro-label puis carte de surface (rayon 20).
class FormSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const FormSection({super.key, required this.title, required this.children});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(padding: const EdgeInsets.only(left: 4, bottom: 8), child: MicroLabel(title)),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: context.colors.surface, borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) const SizedBox(height: 14),
                  children[i],
                ],
              ],
            ),
          ),
        ],
      );
}

/// Pastille de filtre : sélectionnée en `inverse`, sinon surface et bordure.
class FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? trailingIcon;

  const FilterPill({super.key, required this.label, required this.selected, required this.onTap, this.trailingIcon});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = selected ? c.onInverse : c.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? c.inverse : c.surface,
        shape: StadiumBorder(side: BorderSide(color: selected ? c.inverse : c.border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.fromLTRB(14, 8, trailingIcon == null ? 14 : 9, 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, height: 1.2, color: fg)),
                if (trailingIcon != null) ...[
                  const SizedBox(width: 2),
                  Icon(trailingIcon, size: 18, color: fg),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Rangée de pastilles de filtre exclusives, défilable horizontalement.
class FilterPillBar extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;
  final List<Widget> trailing;
  final EdgeInsetsGeometry padding;

  const FilterPillBar({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
    this.trailing = const [],
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: padding,
        child: Row(
          children: [
            for (var i = 0; i < labels.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              FilterPill(label: labels[i], selected: i == selected, onTap: () => onSelected(i)),
            ],
            for (final t in trailing) ...[const SizedBox(width: 8), t],
          ],
        ),
      );
}

/// Champ mot de passe avec bouton Afficher / Masquer.
class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final List<String>? autofillHints;
  final String hintText;

  const PasswordField({
    super.key,
    required this.controller,
    this.validator,
    this.textInputAction,
    this.onSubmitted,
    this.autofillHints,
    this.hintText = '••••••••',
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => TextFormField(
        autovalidateMode: AutovalidateMode.onUserInteraction,
        controller: widget.controller,
        obscureText: _hidden,
        enableSuggestions: false,
        autocorrect: false,
        textInputAction: widget.textInputAction,
        onFieldSubmitted: widget.onSubmitted,
        autofillHints: widget.autofillHints,
        validator: widget.validator,
        decoration: InputDecoration(
          hintText: widget.hintText,
          prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
          suffixIcon: IconButton(
            tooltip: _hidden ? 'Afficher le mot de passe' : 'Masquer le mot de passe',
            onPressed: () => setState(() => _hidden = !_hidden),
            icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 20),
          ),
        ),
      );
}

/// Validation d'e-mail partagée (connexion, inscription).
String? validateEmail(String? v) {
  final value = v?.trim() ?? '';
  if (value.isEmpty) return "L'e-mail est obligatoire";
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) return 'E-mail invalide';
  return null;
}
