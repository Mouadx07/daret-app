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

const _moisCourts = [
  'janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.',
];
const _mois = [
  'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
  'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre',
];

/// "15 janv."
String formatDayMonth(DateTime d) => '${d.day}\u00A0${_moisCourts[d.month - 1]}';

/// "janv." (axe du graphique mensuel)
String formatMonthShort(DateTime d) => _moisCourts[d.month - 1];

/// "15 avril 2027"
String formatLongDate(DateTime d) => '${d.day} ${_mois[d.month - 1]} ${d.year}';

/// Jours calendaires entre aujourd'hui et `d` (négatif si la date est passée).
int daysUntil(DateTime d, {DateTime? now}) {
  final n = now ?? DateTime.now();
  return DateTime(d.year, d.month, d.day).difference(DateTime(n.year, n.month, n.day)).inDays;
}

/// "dans 4 jours", "demain", "aujourd'hui", "en retard de 2 j".
String dueInLabel(int days) => switch (days) {
      0 => "aujourd'hui",
      1 => 'demain',
      > 1 => 'dans $days jours',
      _ => 'en retard de ${-days}\u00A0j',
    };

/// Prénom d'un nom complet : "Hamza Mansouri" → "Hamza".
String firstNameOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  return parts.isEmpty ? name : parts.first;
}

/// Prénom et initiale du nom : "Rachid Zerouali" → "Rachid Z.".
String shortNameOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
  if (parts.length < 2) return name.trim();
  return '${parts.first} ${parts.last[0].toUpperCase()}.';
}

/// Libellé court de la périodicité, pour les lignes de liste.
String periodiciteShort(String p) => switch (p) {
      'HEBDOMADAIRE' => 'hebdo',
      'QUINZAINE' => 'quinzaine',
      'MENSUELLE' => 'mensuelle',
      _ => p.toLowerCase(),
    };

/// Unité de la périodicité : "500 MAD / mois".
String periodiciteUnit(String p) => switch (p) {
      'HEBDOMADAIRE' => 'semaine',
      'QUINZAINE' => 'quinzaine',
      _ => 'mois',
    };

String periodiciteLabel(String p) => switch (p) {
      'HEBDOMADAIRE' => 'Hebdomadaire',
      'QUINZAINE' => 'Quinzaine',
      'MENSUELLE' => 'Mensuelle',
      _ => p,
    };
