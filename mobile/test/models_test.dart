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
    expect(d.toursVerses, 0);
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
    });
    expect(d.tourActuel, 4);
    expect(d.maPosition, 7);
    expect(d.toursVerses, 3);
    expect(d.estMonTour, isFalse);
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
}
