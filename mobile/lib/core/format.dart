import 'package:intl/intl.dart';

/// Montant au format "5 000 MAD" : espace fine insécable entre les milliers,
/// espace insécable avant la devise.
String formatMad(double v) => '${formatAmount(v)}\u00A0MAD';

/// Montant sans devise : "5 000".
String formatAmount(double v) =>
    NumberFormat('#,##0.##', 'en_US').format(v).replaceAll(',', '\u202F');

/// Initiales d'un nom complet : "Hamza Mansouri" → "HM".
String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return (parts.first[0] + parts.last[0]).toUpperCase();
}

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
