import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';

/// Montant en MAD, chiffres tabulaires, police d'affichage.
/// Si `currencySize` est donné, "MAD" est plus petit et aligné sur la ligne de base
/// (montant du hero, écran de paiement).
class AmountText extends StatelessWidget {
  final double amount;
  final double size;
  final FontWeight weight;
  final Color? color;
  final double? letterSpacing;
  final double? currencySize;
  final Color? currencyColor;
  final FontWeight currencyWeight;
  final TextAlign? textAlign;

  /// Compte de 0 jusqu'au montant au premier affichage (sauf animations réduites).
  final bool animate;

  const AmountText(
    this.amount, {
    super.key,
    this.size = 17,
    this.weight = FontWeight.w800,
    this.color,
    this.letterSpacing,
    this.currencySize,
    this.currencyColor,
    this.currencyWeight = FontWeight.w600,
    this.textAlign,
    this.animate = false,
  });

  /// Grand montant du hero : 58/800, "MAD" 18/600.
  const AmountText.hero(
    this.amount, {
    super.key,
    this.color,
    this.currencyColor,
    this.textAlign,
    this.animate = false,
  })  : size = 58,
        weight = FontWeight.w800,
        letterSpacing = -2.3,
        currencySize = 18,
        currencyWeight = FontWeight.w600;

  static const countUpDuration = Duration(milliseconds: 900);

  @override
  Widget build(BuildContext context) {
    if (!animate) return _text(context, amount);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: amount),
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : countUpDuration,
      curve: Curves.easeOutCubic,
      // Valeurs entières pendant le comptage, montant exact à la fin.
      builder: (context, v, _) => _text(context, v == amount ? amount : v.roundToDouble()),
    );
  }

  Widget _text(BuildContext context, double amount) {
    final c = context.colors;
    final base = TextStyle(
      fontFamily: AppFonts.display,
      fontFeatures: AppFonts.tabular,
      fontSize: size,
      fontWeight: weight,
      height: currencySize == null ? 1.15 : 1,
      letterSpacing: letterSpacing ?? (size >= 30 ? -size * 0.04 : -size * 0.01),
      color: color ?? c.textPrimary,
    );
    if (currencySize == null) {
      return Text(
        formatMad(amount),
        style: base,
        textAlign: textAlign,
        maxLines: 1,
        semanticsLabel: formatMad(this.amount),
      );
    }
    return Text.rich(
      TextSpan(children: [
        TextSpan(text: formatAmount(amount)),
        // Espace de 8 px environ entre le nombre et la devise, comme sur les maquettes.
        TextSpan(text: ' ', style: base.copyWith(fontSize: currencySize, letterSpacing: 0)),
        TextSpan(
          text: 'MAD',
          style: base.copyWith(
            fontSize: currencySize,
            fontWeight: currencyWeight,
            letterSpacing: 0,
            color: currencyColor ?? c.textMuted,
          ),
        ),
      ]),
      style: base,
      textAlign: textAlign,
      maxLines: 1,
      semanticsLabel: formatMad(this.amount),
    );
  }
}
