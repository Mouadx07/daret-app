import 'package:daret_mobile/core/theme.dart';
import 'package:daret_mobile/features/darets/pay_screen.dart';
import 'package:daret_mobile/shared/slide_to_confirm.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

PayArgs _args({int lateDays = 0}) => PayArgs(
      cycleId: 0,
      daretId: 0,
      daretNom: 'Famille Bennani',
      montant: 500,
      dateEcheance: DateTime.now().add(Duration(days: lateDays == 0 ? 4 : -lateDays)),
      statut: lateDays == 0 ? 'EN_ATTENTE' : 'EN_RETARD',
      currentScore: 92,
      isDemo: true,
    );

Future<void> _pump(WidgetTester tester, PayArgs args, {ThemeData? theme}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    child: MaterialApp(theme: theme ?? buildTheme(), home: PayScreen(args: args)),
  ));
  await tester.pump();
}

void main() {
  testWidgets('la confirmation affiche le ticket et la glissière', (tester) async {
    await _pump(tester, _args());
    expect(tester.takeException(), isNull);
    expect(find.text('Confirmer le paiement'), findsOneWidget);
    expect(find.text('Glisser pour payer'), findsOneWidget);
    expect(find.text('Paiement simulé'), findsOneWidget);
    expect(find.textContaining('Payé à temps'), findsOneWidget);
    // La glissière occupe toute la largeur utile (390 - 2 × 16).
    expect(tester.getSize(find.byType(SlideToConfirm)).width, 358);
  });

  testWidgets('le retard affiche l\'alerte et le malus, en sombre aussi', (tester) async {
    await _pump(tester, _args(lateDays: 5), theme: buildDarkTheme());
    expect(tester.takeException(), isNull);
    expect(find.text('Cotisation en retard de 5 jours'), findsOneWidget);
    expect(find.textContaining('Malus de 5 points'), findsOneWidget);
  });

  testWidgets('confirmer mène à l\'écran de succès', (tester) async {
    await _pump(tester, _args());
    await tester.longPress(find.byType(SlideToConfirm));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Paiement confirmé'), findsOneWidget);
  });
}
