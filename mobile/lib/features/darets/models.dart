import '../../core/format.dart';

double _d(dynamic v) => (v as num).toDouble();

class PageData<T> {
  final List<T> items;
  final int page;
  final int totalPages;
  PageData(this.items, this.page, this.totalPages);
}

class NextDue {
  final int daretId;
  final String daretNom;
  final int cycleId;
  final DateTime dateEcheance;
  final double montant;
  final String statut;
  NextDue.fromJson(Map<String, dynamic> j)
      : daretId = j['daretId'] as int,
        daretNom = j['daretNom'] as String,
        cycleId = j['cycleId'] as int,
        dateEcheance = DateTime.parse(j['dateEcheance'] as String),
        montant = _d(j['montant']),
        statut = j['statut'] as String;
}

class Dashboard {
  final double score;
  final int daretsActives;
  final double totalCotise;
  final int cotisationsEnAttente;
  final NextDue? prochaineEcheance;
  Dashboard.fromJson(Map<String, dynamic> j)
      : score = _d(j['scoreFiabilite']),
        daretsActives = j['daretsActives'] as int,
        totalCotise = _d(j['totalCotise']),
        cotisationsEnAttente = j['cotisationsEnAttente'] as int,
        prochaineEcheance = j['prochaineEcheance'] == null
            ? null
            : NextDue.fromJson(j['prochaineEcheance'] as Map<String, dynamic>);
}

class Daret {
  final int id;
  final String nom;
  final double montant;
  final String periodicite;
  final DateTime dateDebut;
  final int nombreMembres;
  final int membresInscrits;
  final String codeInvitation;
  final String statut;
  final int organisateurId;
  final String organisateurNom;
  final int? graineTirage;
  final DateTime? dateTirage;
  /// Numéro du tour en cours (null si la daret n'est pas en cours).
  final int? tourActuel;
  /// Ordre de passage de l'utilisateur connecté (null avant le tirage).
  final int? maPosition;
  /// Statut d'adhésion de l'utilisateur connecté (null s'il n'est pas inscrit).
  final String? monStatut;

  Daret.fromJson(Map<String, dynamic> j)
      : id = j['id'] as int,
        nom = j['nom'] as String,
        montant = _d(j['montant']),
        periodicite = j['periodicite'] as String,
        dateDebut = DateTime.parse(j['dateDebut'] as String),
        nombreMembres = j['nombreMembres'] as int,
        membresInscrits = j['membresInscrits'] as int,
        codeInvitation = j['codeInvitation'] as String,
        statut = j['statut'] as String,
        organisateurId = j['organisateurId'] as int,
        organisateurNom = j['organisateurNom'] as String,
        graineTirage = j['graineTirage'] as int?,
        dateTirage = j['dateTirage'] == null ? null : parseDt(j['dateTirage'] as String),
        tourActuel = j['tourActuel'] as int?,
        maPosition = j['maPosition'] as int?,
        monStatut = j['monStatut'] as String?;

  double get cagnotte => montant * nombreMembres;

  /// Tours déjà versés (avant le tour en cours).
  int get toursVerses => switch (statut) {
        'TERMINEE' => nombreMembres,
        _ => tourActuel == null ? 0 : tourActuel! - 1,
      };

  /// Vrai si la cagnotte du tour en cours revient à l'utilisateur.
  bool get estMonTour => tourActuel != null && tourActuel == maPosition;

  /// Vrai tant que l'organisateur n'a pas accepté la demande d'adhésion.
  bool get demandeEnAttente => monStatut == 'EN_ATTENTE';
}

class Member {
  final int membershipId;
  final int userId;
  final String nom;
  final int? ordrePassage;
  final String statut;
  final double score;
  Member.fromJson(Map<String, dynamic> j)
      : membershipId = j['membershipId'] as int,
        userId = j['userId'] as int,
        nom = j['nom'] as String,
        ordrePassage = j['ordrePassage'] as int?,
        statut = j['statut'] as String,
        score = _d(j['scoreFiabilite']);
}

class CycleItem {
  final int id;
  final int numero;
  final DateTime dateEcheance;
  final double cagnotte;
  final String statut;
  final String beneficiaireNom;
  final int payees;
  final int total;
  /// Membres actifs qui n'ont pas encore payé ce tour.
  final List<PendingPayer> enAttente;
  CycleItem.fromJson(Map<String, dynamic> j)
      : id = j['id'] as int,
        numero = j['numero'] as int,
        dateEcheance = DateTime.parse(j['dateEcheance'] as String),
        cagnotte = _d(j['cagnotte']),
        statut = j['statut'] as String,
        beneficiaireNom = j['beneficiaireNom'] as String,
        payees = j['cotisationsPayees'] as int,
        total = j['cotisationsTotal'] as int,
        enAttente = ((j['enAttente'] as List?) ?? const [])
            .map((e) => PendingPayer.fromJson(e as Map<String, dynamic>))
            .toList();
}

class PendingPayer {
  final int userId;
  final String nom;
  final String statut;
  PendingPayer.fromJson(Map<String, dynamic> j)
      : userId = j['userId'] as int,
        nom = j['nom'] as String,
        statut = j['statut'] as String;
}

class ContributionItem {
  final int id;
  final int cycleId;
  final int cycleNumero;
  final int daretId;
  final String daretNom;
  final DateTime dateEcheance;
  final double montant;
  final DateTime? datePaiement;
  final String? codeRecu;
  final String statut;
  ContributionItem.fromJson(Map<String, dynamic> j)
      : id = j['id'] as int,
        cycleId = j['cycleId'] as int,
        cycleNumero = j['cycleNumero'] as int,
        daretId = j['daretId'] as int,
        daretNom = j['daretNom'] as String,
        dateEcheance = DateTime.parse(j['dateEcheance'] as String),
        montant = _d(j['montant']),
        datePaiement = j['datePaiement'] == null ? null : parseDt(j['datePaiement'] as String),
        codeRecu = j['codeRecu'] as String?,
        statut = j['statut'] as String;
}

class Receipt {
  final String codeRecu;
  final String daretNom;
  final int cycleNumero;
  final String membreNom;
  final double montant;
  final DateTime datePaiement;
  Receipt.fromJson(Map<String, dynamic> j)
      : codeRecu = j['codeRecu'] as String,
        daretNom = j['daretNom'] as String,
        cycleNumero = j['cycleNumero'] as int,
        membreNom = j['membreNom'] as String,
        montant = _d(j['montant']),
        datePaiement = parseDt(j['datePaiement'] as String);
}

class AppNotification {
  final int id;
  final String message;
  final String type;
  final bool lue;
  final DateTime dateEnvoi;

  /// Daret concernée (null pour une notification générale).
  final int? daretId;
  AppNotification.fromJson(Map<String, dynamic> j)
      : id = j['id'] as int,
        message = j['message'] as String,
        type = j['type'] as String,
        lue = j['lue'] as bool,
        dateEnvoi = parseDt(j['dateEnvoi'] as String),
        daretId = j['daretId'] as int?;
}

class AdminStats {
  final int utilisateurs;
  final int utilisateursSuspendus;
  final int darets;
  final int daretsEnCours;
  final double volumeCotisationsSimulees;
  AdminStats.fromJson(Map<String, dynamic> j)
      : utilisateurs = j['utilisateurs'] as int,
        utilisateursSuspendus = j['utilisateursSuspendus'] as int,
        darets = j['darets'] as int,
        daretsEnCours = j['daretsEnCours'] as int,
        volumeCotisationsSimulees = _d(j['volumeCotisationsSimulees']);
}

class AdminUser {
  final int id;
  final String nom;
  final String email;
  final String role;
  final String statut;
  final double score;
  AdminUser.fromJson(Map<String, dynamic> j)
      : id = j['id'] as int,
        nom = j['nom'] as String,
        email = j['email'] as String,
        role = j['role'] as String,
        statut = j['statut'] as String,
        score = _d(j['scoreFiabilite']);
}

class SignalementItem {
  final int id;
  final int daretId;
  final String daretNom;
  final String auteurNom;
  final String motif;
  final bool resolu;
  final DateTime dateCreation;
  SignalementItem.fromJson(Map<String, dynamic> j)
      : id = j['id'] as int,
        daretId = j['daretId'] as int,
        daretNom = j['daretNom'] as String,
        auteurNom = j['auteurNom'] as String,
        motif = j['motif'] as String,
        resolu = j['resolu'] as bool,
        dateCreation = parseDt(j['dateCreation'] as String);
}
