# Daret

**Application mobile de tontine et d'épargne collective.**

Daret transforme la tontine traditionnelle (la *daret*), souvent gérée sur un carnet et fondée sur la seule confiance, en un processus clair et traçable : invitation par code, ordre de passage vérifiable, tours générés automatiquement, paiements tracés par des reçus vérifiables et score de fiabilité pour chaque membre.

Projet de fin de module réalisé à l'EMSI par **Mohamed Amine Nabil** et **Mouad Handaji**.

---

## Sommaire

1. [Fonctionnalités](#fonctionnalités)
2. [Captures d'écran](#captures-décran)
3. [Stack technique](#stack-technique)
4. [Architecture](#architecture)
5. [Installation et lancement](#installation-et-lancement)
6. [Données et comptes de démonstration](#données-et-comptes-de-démonstration)
7. [API REST](#api-rest)
8. [Tests et qualité](#tests-et-qualité)
9. [Structure du dépôt](#structure-du-dépôt)

---

## Fonctionnalités

### Pour les membres
- **Compte et session** : inscription, connexion par JWT, jeton conservé dans le stockage sécurisé du téléphone, déconnexion automatique à l'expiration.
- **Accueil** : prochaine cotisation à régler avec son échéance, liste des darets avec un mini-cadran (tour en cours, position de l'utilisateur, statut).
- **Rejoindre une daret** par son code d'invitation ; la demande reste en attente jusqu'à validation par l'organisateur.
- **Détail d'une daret** : cadran de passage des membres, carte « Votre tour », collecte du tour en cours (membres ayant payé / restant à payer), onglets Membres, Tours et Cotisations.
- **Paiement simulé** d'une cotisation avec confirmation par glissement, avertissement en cas de retard et effet sur le score.
- **Reçu** avec code unique `REC-XXXXXXXXXXXX`, QR code et export PDF.
- **Vérification d'un reçu** par scan du QR code ou saisie manuelle du code.
- **Tableau de bord** : score de fiabilité, total cotisé, darets actives, graphique mensuel des cotisations.
- **Notifications** regroupées par période (invitation, ordre fixé, paiement reçu, « C'est votre tour », rappels).
- **Profil** : informations personnelles, changement de mot de passe, thème Système / Clair / Sombre mémorisé.

### Pour les organisateurs
- **Création et modification** d'une daret (montant, périodicité, nombre de membres, date de début) avec aperçu en direct de la cagnotte et du calendrier.
- **Partage du code** d'invitation (code en grand, QR code, copie et partage).
- **Gestion des membres** : validation, suspension, retrait.
- **Ordre de passage** par tirage au sort animé ou ordre manuel par glisser-déposer.
- **Clôture d'un tour** ; un tour se clôture aussi automatiquement quand tous les membres actifs ont payé.

### Pour l'administrateur
- Statistiques globales, liste des comptes (recherche, suspension), liste des darets, traitement des signalements et déclenchement manuel de la tâche quotidienne (retards et rappels).

### Règles métier
- Cycle de vie d'une daret : `OUVERTE` → `EN_COURS` → `TERMINEE` (ou `ANNULEE`). Le démarrage exige une daret complète dont tous les membres sont actifs.
- Un tour par membre ; la cagnotte vaut *montant × nombre de membres* et revient au bénéficiaire du tour.
- Score de fiabilité : `100 × paiements à temps / échéances`, moins 5 points par paiement réglé avec plus de 3 jours de retard, borné entre 0 et 100.
- Le paiement est **simulé** : aucune transaction réelle n'est effectuée.

---

## Captures d'écran

> Les images sont à déposer dans `docs/screenshots/`.

| Connexion | Accueil | Détail d'une daret |
|:---:|:---:|:---:|
| ![Connexion](docs/screenshots/login.png) | ![Accueil](docs/screenshots/home.png) | ![Détail](docs/screenshots/detail.png) |

| Paiement | Reçu | Tableau de bord |
|:---:|:---:|:---:|
| ![Paiement](docs/screenshots/pay.png) | ![Reçu](docs/screenshots/receipt.png) | ![Tableau de bord](docs/screenshots/dashboard.png) |

| Accueil (sombre) | Détail (sombre) | Administration |
|:---:|:---:|:---:|
| ![Accueil sombre](docs/screenshots/home-dark.png) | ![Détail sombre](docs/screenshots/detail-dark.png) | ![Administration](docs/screenshots/admin.png) |

---

## Stack technique

| Partie | Technologies |
|---|---|
| Application mobile | Flutter (Dart 3), Riverpod, GoRouter, Dio, flutter_secure_storage, shared_preferences, qr_flutter, mobile_scanner, pdf / printing, fl_chart |
| Serveur | Java 17, Spring Boot 3, Spring Security + JWT, Spring Data JPA, Bean Validation, springdoc-openapi (Swagger) |
| Base de données | PostgreSQL 16 |
| Infrastructure | Docker, Docker Compose, GitHub Actions |

---

## Architecture

```
┌──────────────────────┐   HTTPS / JSON (JWT)   ┌──────────────────────┐        ┌──────────────┐
│  Application Flutter │ ─────────────────────▶ │  API Spring Boot     │ ─────▶ │  PostgreSQL  │
│  Riverpod · GoRouter │ ◀───────────────────── │  /api/v1/*           │ ◀───── │              │
└──────────────────────┘                        └──────────────────────┘        └──────────────┘
```

### Serveur (`backend/`)
Architecture en couches classique :
- `controller/` et `dto/` : endpoints REST `/api/v1/*`, validés par Bean Validation et documentés dans Swagger.
- `service/` : logique métier (`AuthService`, `DaretService`, `PaymentService`, `ScoreService`, `ReminderService`, `DashboardService`, `NotificationService`, `AdminService`), transactions `@Transactional` et tâches planifiées `@Scheduled` (retards et rappels quotidiens).
- `repository/` : accès aux données avec Spring Data JPA (requêtes paginées et filtrées).
- `entity/` et `enums/` : `User`, `Daret`, `Membership`, `Cycle`, `Contribution`, `Notification` et leurs statuts.
- `security/` et `config/` : filtre JWT, CORS, création du compte administrateur et jeu de démonstration (profil `demo`).

### Application mobile (`mobile/`)
Organisation par fonctionnalités :
- `core/` : configuration, client Dio avec intercepteur JWT, stockage du jeton, routeur GoRouter, thème « Majorelle » (clair et sombre) et formatage.
- `shared/` : composants communs (cadran de passage, mini-cadran, boutons d'action, glisser pour payer, barre de segments, statuts, motif zellige, barre de navigation).
- `features/` : `auth`, `home`, `darets`, `notifications`, `profile`. Chaque ressource est exposée par un fournisseur Riverpod ; l'accès à l'API est regroupé dans `darets_repository.dart`.

Le détail est dans [mobile/README.md](mobile/README.md).

---

## Installation et lancement

### Prérequis
- Docker Desktop (avec Docker Compose)
- Flutter, canal stable
- Chrome ou un émulateur Android

### 1. Configuration

```bash
cp .env.example .env
```

Renseigner les valeurs de `.env` :

| Variable | Rôle |
|---|---|
| `POSTGRES_DB`, `POSTGRES_USER`, `POSTGRES_PASSWORD` | Base PostgreSQL |
| `JWT_SECRET` | Clé de signature des jetons (`openssl rand -base64 32`) |
| `ADMIN_EMAIL`, `ADMIN_PASSWORD` | Compte administrateur créé au démarrage |
| `SPRING_PROFILES_ACTIVE` | `demo` pour charger le jeu de démonstration, vide sinon |
| `DEMO_PASSWORD` | Mot de passe commun aux comptes de démonstration |

Le fichier `.env` n'est jamais versionné.

### 2. Serveur

```bash
docker compose up --build
```

- API : http://localhost:8080/api/v1
- Swagger : http://localhost:8080/swagger-ui.html

### 3. Application mobile

```bash
cd mobile
flutter pub get

# Navigateur
flutter run -d chrome --web-port 5000 --dart-define=API_URL=http://localhost:8080/api/v1

# Émulateur Android (l'adresse par défaut cible déjà la machine hôte)
flutter run

# Téléphone réel sur le même réseau
flutter run --dart-define=API_URL=http://IP_DU_PC:8080/api/v1
```

---

## Données et comptes de démonstration

Avec `SPRING_PROFILES_ACTIVE=demo`, le serveur insère au premier démarrage un jeu de données cohérent (l'insertion n'a lieu qu'une fois) :

| Daret | Paramètres | État |
|---|---|---|
| Famille Bennani | 500 MAD, mensuelle, 10 membres | Tour 4 en cours, 7 cotisations sur 10 reçues, Salma en position 7 |
| Collègues EMSI | 200 MAD, hebdomadaire, 6 membres | Tour 2 en cours, Salma en position 4 |
| Voyage Chefchaouen | 300 MAD, mensuelle, 8 places | Ouverte, 5 inscrits, organisée par Salma, une demande en attente |

| Compte | E-mail | Mot de passe |
|---|---|---|
| Utilisatrice principale | `salma.bennani@daret.ma` | valeur de `DEMO_PASSWORD` |
| Autres membres | `karim.bennani@daret.ma`, `nadia.ennaji@daret.ma`, `youssef.amrani@daret.ma`, … | valeur de `DEMO_PASSWORD` |
| Administrateur | valeur de `ADMIN_EMAIL` | valeur de `ADMIN_PASSWORD` |

Sans le profil `demo`, seul le compte administrateur est créé ; les autres comptes s'inscrivent depuis l'application.

### Scénario de démonstration
1. Se connecter avec le compte de Salma : accueil, prochaine cotisation et mini-cadrans.
2. Ouvrir « Famille Bennani » : cadran de passage, carte « Votre tour », collecte du tour 4.
3. Payer la cotisation en glissant, puis afficher le reçu, son QR code et l'export PDF.
4. Vérifier le reçu depuis l'écran de vérification.
5. Consulter le tableau de bord et les notifications.
6. Passer en mode sombre depuis le profil.
7. Se connecter en administrateur : statistiques, comptes, darets et signalements.

---

## API REST

Préfixe `/api/v1`. Tous les endpoints exigent un jeton JWT, sauf `auth/*`. La documentation complète est dans Swagger.

| Domaine | Routes |
|---|---|
| Authentification | `POST /auth/register`, `POST /auth/login`, `POST /auth/logout` |
| Profil | `GET /users/me`, `PUT /users/me`, `PUT /users/me/password` |
| Darets | `POST /darets`, `GET /darets?q=&statut=&periodicite=&page=&size=`, `GET /darets/{id}`, `PUT /darets/{id}`, `DELETE /darets/{id}` |
| Membres | `POST /darets/join`, `GET /darets/{id}/members`, `PUT /darets/{id}/members/{memberId}/status`, `DELETE /darets/{id}/members/{memberId}`, `POST /darets/{id}/leave` |
| Ordre et tours | `POST /darets/{id}/draw`, `PUT /darets/{id}/order`, `GET /darets/{id}/cycles`, `POST /cycles/{id}/close?force=` |
| Cotisations et reçus | `POST /cycles/{id}/contributions`, `GET /contributions/me?statut=`, `GET /contributions/{id}/receipt`, `GET /receipts/verify/{code}` |
| Tableau de bord | `GET /dashboard` |
| Notifications | `GET /notifications?lue=`, `PUT /notifications/{id}/read` |
| Signalements | `POST /reports` |
| Administration (`ROLE_ADMIN`) | `GET /admin/users`, `PUT /admin/users/{id}/status`, `GET /admin/darets`, `GET /admin/stats`, `GET /admin/reports`, `PUT /admin/reports/{id}/resolve`, `POST /admin/jobs/run-daily` |

---

## Tests et qualité

```bash
# Application mobile
cd mobile
flutter analyze
flutter test

# Serveur (sans Maven installé localement)
docker run --rm -v "$(pwd)/backend:/app" -w /app maven:3.9-eclipse-temurin-17 mvn -q test
```

- **Serveur** : jetons JWT (validité, falsification, expiration), calendrier des tours selon la périodicité, score de fiabilité, réponses des darets (tour actuel, position) et notifications liées à une daret.
- **Application** : lecture des modèles JSON, correspondance entre statuts et libellés, rendu des composants partagés (cadran, position « Vous ») et des écrans principaux.
- **Analyse statique** : `flutter analyze` sans erreur ni avertissement.
- **Intégration continue** : GitHub Actions lance les tests Maven et `flutter analyze` / `flutter test` à chaque envoi sur `main` et à chaque demande de fusion.

---

## Structure du dépôt

```
daret/
├── backend/              API Spring Boot (Java 17, Maven, Dockerfile)
├── mobile/               Application Flutter
├── docs/
│   ├── rapport/          Rapport du projet (LaTeX) et figures
│   └── screenshots/      Captures d'écran du README
├── .github/workflows/    Intégration continue
├── docker-compose.yml    PostgreSQL + API
└── .env.example          Modèle de configuration
```
