import 'package:daret_mobile/core/format.dart';
import 'package:daret_mobile/features/darets/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Daret.fromJson lit les champs et calcule la cagnotte', () {
    final d = Daret.fromJson({
      'id': 1,
      'nom': 'Daret famille',
      'montant': 100,
      'periodicite': 'MENSUELLE',
      'dateDebut': '2027-01-15',
      'nombreMembres': 5,
      'membresInscrits': 3,
      'codeInvitation': 'ABCD2345',
      'statut': 'OUVERTE',
      'organisateurId': 7,
      'organisateurNom': 'Amine',
      'graineTirage': null,
      'dateTirage': null,
    });
    expect(d.cagnotte, 500);
    expect(d.dateDebut, DateTime(2027, 1, 15));
    expect(d.graineTirage, isNull);
    expect(d.tourActuel, isNull);
    expect(d.maPosition, isNull);
    expect(d.monStatut, isNull);
    expect(d.demandeEnAttente, isFalse);
    expect(d.toursVerses, 0);
  });

  test('Daret.fromJson signale une demande en attente', () {
    final d = Daret.fromJson({
      'id': 3,
      'nom': 'Voyage',
      'montant': 300,
      'periodicite': 'MENSUELLE',
      'dateDebut': '2027-02-01',
      'nombreMembres': 8,
      'membresInscrits': 6,
      'codeInvitation': 'VOYAGE23',
      'statut': 'OUVERTE',
      'organisateurId': 1,
      'organisateurNom': 'Mouad',
      'monStatut': 'EN_ATTENTE',
    });
    expect(d.demandeEnAttente, isTrue);
  });

  test('Daret.fromJson lit le tour actuel et la position', () {
    final d = Daret.fromJson({
      'id': 2,
      'nom': 'Famille Bennani',
      'montant': 500,
      'periodicite': 'MENSUELLE',
      'dateDebut': '2026-10-22',
      'nombreMembres': 10,
      'membresInscrits': 10,
      'codeInvitation': 'FAMBENNA',
      'statut': 'EN_COURS',
      'organisateurId': 3,
      'organisateurNom': 'Karim Bennani',
      'graineTirage': null,
      'dateTirage': '2026-10-16T20:30:00',
      'tourActuel': 4,
      'maPosition': 7,
      'monStatut': 'ACTIF',
    });
    expect(d.tourActuel, 4);
    expect(d.maPosition, 7);
    expect(d.toursVerses, 3);
    expect(d.estMonTour, isFalse);
    expect(d.demandeEnAttente, isFalse);
  });

  test('AppNotification.fromJson lit le daretId facultatif', () {
    final liee = AppNotification.fromJson({
      'id': 1,
      'message': 'Votre tour',
      'type': 'VOTRE_TOUR',
      'lue': false,
      'dateEnvoi': '2026-12-18T08:00:00',
      'daretId': 12,
    });
    final generale = AppNotification.fromJson({
      'id': 2,
      'message': 'Bienvenue',
      'type': 'INVITATION',
      'lue': true,
      'dateEnvoi': '2026-12-18T08:00:00',
    });
    expect(liee.daretId, 12);
    expect(generale.daretId, isNull);
  });

  test('parseDt accepte les dates Java à 9 décimales', () {
    final d = parseDt('2026-12-12T10:23:45.123456789');
    expect(d.year, 2026);
    expect(d.microsecond, 456);
  });

  test('formatMad groupe les milliers', () {
    expect(formatMad(1500), '1\u202F500\u00A0MAD');
  });

  test('CycleItem.fromJson lit les membres en attente', () {
    final c = CycleItem.fromJson({
      'id': 4,
      'numero': 4,
      'dateEcheance': '2027-01-15',
      'cagnotte': 5000,
      'statut': 'EN_COURS',
      'beneficiaireMembershipId': 9,
      'beneficiaireNom': 'Hamza Mansouri',
      'cotisationsPayees': 7,
      'cotisationsTotal': 10,
      'enAttente': [
        {'userId': 1, 'nom': 'Salma Bennani', 'statut': 'EN_ATTENTE'},
        {'userId': 8, 'nom': 'Rachid Zerouali', 'statut': 'EN_RETARD'},
      ],
    });
    expect(c.enAttente, hasLength(2));
    expect(c.enAttente.last.statut, 'EN_RETARD');

    final ancien = CycleItem.fromJson({
      'id': 1,
      'numero': 1,
      'dateEcheance': '2026-11-15',
      'cagnotte': 5000,
      'statut': 'CLOTURE',
      'beneficiaireNom': 'Karim Bennani',
      'cotisationsPayees': 10,
      'cotisationsTotal': 10,
    });
    expect(ancien.enAttente, isEmpty);
  });

  test('dates et noms au format court', () {
    expect(formatDayMonth(DateTime(2027, 1, 15)), '15 janv.');
    expect(formatLongDate(DateTime(2027, 4, 15)), '15 avril 2027');
    expect(daysUntil(DateTime(2027, 1, 15), now: DateTime(2027, 1, 11, 22)), 4);
    expect(dueInLabel(4), 'dans 4 jours');
    expect(dueInLabel(1), 'demain');
    expect(dueInLabel(0), "aujourd'hui");
    expect(dueInLabel(-2), 'en retard de 2 j');
    expect(shortNameOf('Rachid Zerouali'), 'Rachid Z.');
    expect(firstNameOf('Hamza Mansouri'), 'Hamza');
  });
}
