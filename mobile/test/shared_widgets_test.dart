import 'package:daret_mobile/core/format.dart';
import 'package:daret_mobile/core/theme.dart';
import 'package:daret_mobile/features/auth/splash_screen.dart';
import 'package:daret_mobile/shared/amount_text.dart';
import 'package:daret_mobile/shared/daret_dial.dart';
import 'package:daret_mobile/shared/mini_dial.dart';
import 'package:daret_mobile/shared/segment_bar.dart';
import 'package:daret_mobile/shared/slide_to_confirm.dart';
import 'package:daret_mobile/shared/status.dart';
import 'package:daret_mobile/shared/ticket_card.dart';
import 'package:daret_mobile/shared/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child, {ThemeData? theme}) => MaterialApp(
      theme: theme ?? buildTheme(),
      home: Scaffold(body: Center(child: child)),
    );

const _names = [
  'Karim Bennani', 'Nadia El Idrissi', 'Youssef Alami', 'Hamza Mansouri', 'Imane Tazi',
  'Omar Lahlou', 'Salma Bennani', 'Rachid Ziani', 'Leila Kettani', 'Mehdi Fassi',
];

void main() {
  group('DaretDial', () {
    testWidgets('affiche un avatar par membre et marque "Vous"', (tester) async {
      final members = [
        for (var i = 0; i < _names.length; i++) DialMember(name: _names[i], isMe: i == 6),
      ];
      await tester.pumpWidget(_wrap(DaretDial(
        members: members,
        currentRound: 4,
        beneficiaryName: 'Hamza',
        amount: 5000,
      )));
      await tester.pumpAndSettle();

      expect(find.byType(DaretDialAvatar), findsNWidgets(10));
      expect(find.text('Vous'), findsOneWidget);
      expect(find.text('HM'), findsOneWidget);
      expect(find.text('Hamza reçoit'), findsOneWidget);

      final slots = tester.widgetList<DaretDialAvatar>(find.byType(DaretDialAvatar)).map((a) => a.slot).toList();
      expect(slots.where((s) => s == DialSlot.done), hasLength(3));
      expect(slots[3], DialSlot.current);
      expect(slots.where((s) => s == DialSlot.upcoming), hasLength(6));

      final me = tester.widget<DaretDialAvatar>(find.widgetWithText(DaretDialAvatar, 'Vous'));
      expect(me.isMe, isTrue);
    });

    testWidgets('sans animation quand elles sont désactivées', (tester) async {
      await tester.pumpWidget(MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: _wrap(const DaretDial(
          members: [DialMember(name: 'A B'), DialMember(name: 'C D', isMe: true)],
          currentRound: 1,
        )),
      ));
      // Une seule frame suffit : rien n'est en cours d'animation.
      expect(tester.hasRunningAnimations, isFalse);
      expect(find.byType(DaretDialAvatar), findsNWidgets(2));
    });

    testWidgets('s\'affiche aussi en thème sombre', (tester) async {
      await tester.pumpWidget(_wrap(
        const DaretDial(members: [DialMember(name: 'A B', isMe: true)], currentRound: null),
        theme: buildDarkTheme(),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Vous'), findsOneWidget);
      expect(find.text('Pas encore commencé'), findsOneWidget);
    });
  });

  group('Statuts', () {
    test('chaque code connu a un libellé français et un ton', () {
      for (final entry in statusCodes.entries) {
        for (final code in entry.value) {
          final info = statusInfo(entry.key, code);
          expect(info.label, isNot(code), reason: '${entry.key.name} / $code');
          expect(info.label.trim(), isNotEmpty);
        }
      }
    });

    test('libellés attendus dans l\'interface', () {
      const expected = {
        (StatusDomain.daret, 'OUVERTE'): 'Ouverte',
        (StatusDomain.daret, 'EN_COURS'): 'En cours',
        (StatusDomain.daret, 'TERMINEE'): 'Terminée',
        (StatusDomain.daret, 'ANNULEE'): 'Annulée',
        (StatusDomain.paiement, 'PAYE'): 'Payé',
        (StatusDomain.paiement, 'EN_ATTENTE'): 'À payer',
        (StatusDomain.paiement, 'EN_RETARD'): 'En retard',
        (StatusDomain.cycle, 'A_VENIR'): 'À venir',
        (StatusDomain.cycle, 'CLOTURE'): 'Clôturé',
        (StatusDomain.membre, 'EN_ATTENTE'): 'En attente',
      };
      expected.forEach((key, label) => expect(statusInfo(key.$1, key.$2).label, label));
      expect(statusInfo(StatusDomain.paiement, 'EN_RETARD').tone, PillTone.danger);
      expect(statusInfo(StatusDomain.daret, 'OUVERTE').tone, PillTone.saffron);
    });

    test('chaque ton a une paire de couleurs dans les deux thèmes', () {
      for (final colors in [AppColors.light, AppColors.dark]) {
        for (final tone in PillTone.values) {
          final (bg, fg) = toneColors(colors, tone);
          expect(bg, isNot(fg));
        }
      }
    });

    testWidgets('StatusPill affiche le libellé', (tester) async {
      await tester.pumpWidget(_wrap(StatusPill.paiement('EN_ATTENTE')));
      expect(find.text('À payer'), findsOneWidget);
    });
  });

  testWidgets('MiniDial et SegmentBar exposent leur état aux lecteurs d\'écran', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_wrap(const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MiniDial(total: 10, currentRound: 4, myPosition: 7),
        MiniDial.open(total: 8, registered: 5),
        SizedBox(width: 300, child: SegmentBar(total: 10, filled: 7)),
      ],
    )));
    expect(find.bySemanticsLabel('Tour 4 sur 10'), findsOneWidget);
    expect(find.bySemanticsLabel('5 sur 8 inscrits'), findsOneWidget);
    expect(find.bySemanticsLabel('7 sur 10 ont payé'), findsOneWidget);
    handle.dispose();
  });

  group('SlideToConfirm', () {
    testWidgets('confirme après un glissement complet', (tester) async {
      var confirmed = 0;
      await tester.pumpWidget(_wrap(SizedBox(
        width: 358,
        child: SlideToConfirm(semanticLabel: 'Glisser pour payer 500 MAD', onConfirmed: () async => confirmed++),
      )));
      await tester.drag(find.byIcon(Icons.keyboard_double_arrow_right_rounded), const Offset(340, 0));
      await tester.pumpAndSettle();
      expect(confirmed, 1);
    });

    testWidgets('revient au départ si relâché trop tôt', (tester) async {
      var confirmed = 0;
      await tester.pumpWidget(_wrap(SizedBox(
        width: 358,
        child: SlideToConfirm(semanticLabel: 'Glisser pour payer', onConfirmed: () async => confirmed++),
      )));
      await tester.drag(find.byIcon(Icons.keyboard_double_arrow_right_rounded), const Offset(120, 0));
      await tester.pumpAndSettle();
      expect(confirmed, 0);
    });

    testWidgets('l\'appui long confirme aussi', (tester) async {
      var confirmed = 0;
      await tester.pumpWidget(_wrap(SizedBox(
        width: 358,
        child: SlideToConfirm(semanticLabel: 'Glisser pour payer', onConfirmed: () async => confirmed++),
      )));
      await tester.longPress(find.byType(SlideToConfirm));
      await tester.pumpAndSettle();
      expect(confirmed, 1);
    });
  });

  testWidgets('TicketCard affiche ses lignes et son pied en clair et en sombre', (tester) async {
    for (final theme in [buildTheme(), buildDarkTheme()]) {
      await tester.pumpWidget(_wrap(
        const SizedBox(
          width: 358,
          child: TicketCard(
            rows: [
              TicketRow(label: 'Daret', value: 'Famille Bennani'),
              TicketRow(label: 'Tour', value: '4 sur 10', tabular: true),
            ],
            footer: Text('Payé à temps'),
          ),
        ),
        theme: theme,
      ));
      expect(find.text('Famille Bennani'), findsOneWidget);
      expect(find.text('4 sur 10'), findsOneWidget);
      expect(find.text('Payé à temps'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  group('Comptage du montant', () {
    testWidgets('part de zéro et finit sur le montant exact', (tester) async {
      await tester.pumpWidget(_wrap(const AmountText(5000, animate: true)));
      expect(find.text(formatMad(0)), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text(formatMad(5000)), findsOneWidget);
    });

    testWidgets('affiche directement le montant si les animations sont réduites', (tester) async {
      await tester.pumpWidget(MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: _wrap(const AmountText(5000, animate: true)),
      ));
      await tester.pump();
      expect(find.text(formatMad(5000)), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('le centre du cadran compte jusqu\'au tour en cours', (tester) async {
      await tester.pumpWidget(_wrap(DaretDial(
        members: [for (final n in _names) DialMember(name: n)],
        currentRound: 4,
        beneficiaryName: 'Hamza',
        amount: 5000,
      )));
      await tester.pumpAndSettle();
      expect(find.textContaining('4/10', findRichText: true), findsOneWidget);
      expect(find.text(formatMad(5000)), findsOneWidget);
    });
  });

  testWidgets('ErrorView propose de réessayer', (tester) async {
    var retries = 0;
    await tester.pumpWidget(_wrap(ErrorView(message: 'Impossible de joindre le serveur', onRetry: () => retries++)));
    expect(find.text('Chargement impossible'), findsOneWidget);
    await tester.tap(find.text('Réessayer'));
    expect(retries, 1);
  });

  testWidgets('l\'écran de démarrage affiche la marque en clair et en sombre', (tester) async {
    for (final theme in [buildTheme(), buildDarkTheme()]) {
      await tester.pumpWidget(MaterialApp(theme: theme, home: const SplashScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Daret'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
