import 'package:intl/intl.dart';

/// Montant au format "5 000 MAD" : espace fine insécable entre les milliers,
/// espace insécable avant la devise.
String formatMad(double v) =>
    '${NumberFormat('#,##0.##', 'en_US').format(v).replaceAll(',', '\u202F')}\u00A0MAD';

String formatDate(DateTime d) => DateFormat('dd/MM/yyyy').format(d);

String formatDateTime(DateTime d) => DateFormat('dd/MM/yyyy HH:mm').format(d);

/// Les dates Java peuvent avoir 9 décimales : on garde 6 chiffres au plus.
DateTime parseDt(String s) =>
    DateTime.parse(s.replaceFirstMapped(RegExp(r'(\.\d{6})\d+'), (m) => m[1]!));

String periodiciteLabel(String p) => switch (p) {
      'HEBDOMADAIRE' => 'Hebdomadaire',
      'QUINZAINE' => 'Quinzaine',
      'MENSUELLE' => 'Mensuelle',
      _ => p,
    };

String daretStatutLabel(String s) => switch (s) {
      'OUVERTE' => 'Ouverte',
      'EN_COURS' => 'En cours',
      'TERMINEE' => 'Terminée',
      'ANNULEE' => 'Annulée',
      _ => s,
    };

String memberStatutLabel(String s) => switch (s) {
      'EN_ATTENTE' => 'En attente',
      'ACTIF' => 'Actif',
      'SUSPENDU' => 'Suspendu',
      'QUITTE' => 'Parti',
      _ => s,
    };

String cycleStatutLabel(String s) => switch (s) {
      'A_VENIR' => 'À venir',
      'EN_COURS' => 'En cours',
      'CLOTURE' => 'Clôturé',
      _ => s,
    };

String paymentStatutLabel(String s) => switch (s) {
      'EN_ATTENTE' => 'À payer',
      'PAYE' => 'Payé',
      'EN_RETARD' => 'En retard',
      _ => s,
    };
