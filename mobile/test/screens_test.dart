import 'package:daret_mobile/core/theme.dart';
import 'package:daret_mobile/features/darets/daret_form.dart';
import 'package:daret_mobile/features/darets/join_daret_screen.dart';
import 'package:daret_mobile/features/darets/models.dart';
import 'package:daret_mobile/features/home/dashboard_screen.dart';
import 'package:daret_mobile/features/notifications/notifications_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

ContributionItem _paid(DateTime d, double montant) => ContributionItem.fromJson({
      'id': 1,
      'cycleId': 1,
      'cycleNumero': 1,
      'daretId': 1,
      'daretNom': 'Famille Bennani',
      'dateEcheance': d.toIso8601String().substring(0, 10),
      'montant': montant,
      'datePaiement': d.toIso8601String(),
      'codeRecu': 'REC-ABCDEF123456',
      'statut': 'PAYE',
    });

Future<void> _pump(WidgetTester tester, Widget child, ThemeData theme) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(child: MaterialApp(theme: theme, home: child)));
  await tester.pump();
}

void main() {
  group('code d\'invitation', () {
    test('garde lettres et chiffres en majuscules', () {
      expect(normalizeInviteCode(' abcd-ef 23 '), 'ABCDEF23');
    });

    test('s\'affiche en deux groupes de quatre', () {
      expect(formatInviteCode('ABCDEF23'), 'ABCD\u2009EF23');
      expect(formatInviteCode('ABC'), 'ABC');
    });
  });

  test('les dates de tour suivent la périodicité, comme le serveur', () {
    final debut = DateTime(2027, 1, 15);
    expect(roundDate(debut, 'MENSUELLE', 0), debut);
    expect(roundDate(debut, 'MENSUELLE', 9), DateTime(2027, 10, 15));
    expect(roundDate(debut, 'HEBDOMADAIRE', 2), DateTime(2027, 1, 29));
    expect(roundDate(debut, 'QUINZAINE', 1), DateTime(2027, 1, 29));
  });

  test('les notifications se rangent par période', () {
    final now = DateTime(2026, 12, 19, 10);
    expect(notificationGroupOf(DateTime(2026, 12, 19, 8), now: now), NotificationGroup.today);
    expect(notificationGroupOf(DateTime(2026, 12, 15), now: now), NotificationGroup.week);
    expect(notificationGroupOf(DateTime(2026, 12, 1), now: now), NotificationGroup.earlier);
  });

  test('les totaux mensuels couvrent six mois, le mois en cours en dernier', () {
    final now = DateTime(2026, 12, 19);
    final totals = monthlyTotals([
      _paid(DateTime(2026, 12, 2), 500),
      _paid(DateTime(2026, 12, 9), 200),
      _paid(DateTime(2026, 10, 2), 500),
      _paid(DateTime(2026, 3, 2), 500),
    ], now: now);
    expect(totals.length, 6);
    expect(totals.first.month, DateTime(2026, 7));
    expect(totals.last.total, 700);
    expect(totals[3].total, 500);
    expect(totals.fold(0.0, (s, e) => s + e.total), 1200);
  });

  for (final (name, theme) in [('clair', buildTheme()), ('sombre', buildDarkTheme())]) {
    testWidgets('formulaire de daret : aperçu en direct ($name)', (tester) async {
      await _pump(
        tester,
        DaretForm(title: 'Nouvelle daret', submitLabel: 'Créer la daret', submitSubtitle: 'Code', onSubmit: (_) async {}),
        theme,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Cagnotte par tour'), findsOneWidget);
      // 500 × 8 par défaut.
      expect(find.textContaining('4\u202F000', findRichText: true), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(2), '10');
      await tester.pump();
      expect(find.textContaining('5\u202F000', findRichText: true), findsOneWidget);
      expect(find.text('10 tours'), findsOneWidget);
    });

    testWidgets('rejoindre : huit cases et bouton actif une fois le code complet ($name)', (tester) async {
      await _pump(tester, const JoinDaretScreen(), theme);
      expect(tester.takeException(), isNull);
      await tester.enterText(find.byType(TextField), 'abcd-ef23xyz');
      await tester.pump();
      for (final ch in 'ABCDEF23'.split('')) {
        expect(find.text(ch), findsOneWidget);
      }
      expect(find.text('Code ABCD\u2009EF23'), findsOneWidget);
    });
  }
}
