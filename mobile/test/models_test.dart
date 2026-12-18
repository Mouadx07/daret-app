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
