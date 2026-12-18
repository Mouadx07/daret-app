# Daret : application de tontine / épargne collective

Projet EMSI (Flutter + Spring Boot) réalisé par Mohamed Amine Nabil et Mouad Handaji.

```
daret/
├── backend/   API REST Spring Boot (Java 17, PostgreSQL, JWT, Swagger)
├── mobile/    Application Flutter (12 écrans, Riverpod, GoRouter, Dio, QR)
├── docker-compose.yml
└── .env.example
```

## Description des modules

### 1. Backend (`backend/`)
API REST sécurisée en **Java 17 / Spring Boot 3** avec **PostgreSQL** et **Spring Security + JWT** :
- `entity/` & `enums/` : 6 entités JPA (`User`, `Daret`, `Membership`, `Cycle`, `Contribution`, `Notification`) et leurs statuts.
- `repository/` : accès aux données via Spring Data JPA (requêtes paginées et filtrées).
- `service/` : logique métier (`AuthService`, `DaretService`, `PaymentService`, `ScoreService`, `ReminderService`, `DashboardService`, `NotificationService`, `AdminService`) avec gestion transactionnelle (`@Transactional`) et tâches planifiées (`@Scheduled`).
- `controller/` & `dto/` : endpoints REST `/api/v1/*` documentés avec Swagger/OpenAPI et validés par Bean Validation.
- `security/` & `config/` : authentification JWT (`JwtService`, `JwtAuthFilter`), CORS, et initialisation du compte administrateur (`DataSeeder`).

### 2. Application Mobile (`mobile/`)
Application **Flutter** (Android, iOS, Web) structurée par fonctionnalités :
- `core/` : configuration API (`Config`), client HTTP `Dio` avec intercepteur JWT, stockage sécurisé du jeton (`TokenStorage`), routage `GoRouter`, thème et formatage.
- `shared/` : barre de navigation à 4 onglets (`Accueil`, `Tableau`, `Alertes`, `Profil`) et widgets réutilisables.
- `features/` : les 12 écrans du cahier des charges — Connexion / Inscription, Accueil, Nouvelle daret + Code d'invitation, Rejoindre par code, Détail (Membres / Tours / Cotisations), Ordre de passage (tirage au sort ou manuel), Paiement simulé & Reçu QR, Vérification de reçu, Tableau de bord avec score et graphique, Centre de notifications, Profil et Espace administrateur.

### 3. Infrastructure (`docker-compose.yml` & `.env.example`)
- **PostgreSQL 16 (`db`)** avec healthcheck et volume persistant `daret_db`.
- **API Spring Boot (`api`)** construite via `backend/Dockerfile` et configurée par variables d'environnement (`.env`).

## Lancer le backend avec Docker

```bash
cp .env.example .env        # puis éditer les valeurs
openssl rand -base64 32     # coller le résultat dans JWT_SECRET
docker compose up --build
```

- API : http://localhost:8080
- Swagger : http://localhost:8080/swagger-ui.html

## Lancer le backend sans Docker

Démarrer PostgreSQL (`docker compose up db`), exporter les variables de `.env`
(`DB_URL`, `DB_USER`, `DB_PASSWORD`, `JWT_SECRET`, `ADMIN_EMAIL`, `ADMIN_PASSWORD`), puis :

```bash
cd backend && mvn spring-boot:run
```

## Endpoints disponibles

Préfixe `/api/v1`. Tout est protégé par JWT sauf `auth/*`, la liste complète est dans Swagger.

| Domaine | Routes |
|---|---|
| Auth | `POST /auth/register`, `/auth/login`, `/auth/logout` |
| Profil | `GET/PUT /users/me`, `PUT /users/me/password` |
| Darets | `POST /darets`, `GET /darets?q=&statut=&periodicite=&page=&size=`, `GET/PUT/DELETE /darets/{id}` |
| Membres | `POST /darets/join`, `GET /darets/{id}/members`, `PUT /darets/{id}/members/{memberId}/status`, `DELETE /darets/{id}/members/{memberId}`, `POST /darets/{id}/leave` |
| Ordre et tours | `POST /darets/{id}/draw`, `PUT /darets/{id}/order`, `GET /darets/{id}/cycles`, `POST /cycles/{id}/close?force=` |
| Cotisations | `POST /cycles/{id}/contributions`, `GET /contributions/me?statut=`, `GET /contributions/{id}/receipt`, `GET /receipts/verify/{code}` |
| Tableau de bord | `GET /dashboard` |
| Notifications | `GET /notifications?lue=`, `PUT /notifications/{id}/read` |
| Admin (ROLE_ADMIN) | `GET /admin/users`, `PUT /admin/users/{id}/status`, `GET /admin/darets`, `GET /admin/stats`, `POST /admin/jobs/run-daily` |

## Scénario de démonstration (Swagger)

1. Créer 3 comptes avec `POST /auth/register` (A, B, C). Se connecter avec A et cliquer sur Authorize.
2. A : `POST /darets` (3 membres, montant 100, date de début aujourd'hui ou plus tard). Noter `codeInvitation`.
3. B et C : `POST /darets/join` avec le code. A : `PUT /darets/{id}/members/{memberId}/status` avec `ACTIF` pour chacun.
4. A : `POST /darets/{id}/draw` (tirage) ou `PUT /darets/{id}/order` (ordre manuel). Les tours sont générés.
5. A, B, C : `POST /cycles/{id}/contributions` sur le tour en cours. Récupérer le reçu avec `GET /contributions/{id}/receipt`.
6. Quand tout le monde a payé, le tour est clôturé et le suivant démarre ; à la fin, la daret passe à `TERMINEE`.
7. Se connecter avec le compte admin : `GET /admin/stats`, et `POST /admin/jobs/run-daily` pour déclencher retards et rappels.

## Comptes de test

- Administrateur : créé au démarrage avec `ADMIN_EMAIL` / `ADMIN_PASSWORD`.
- Membre : créer un compte via `POST /api/v1/auth/register`.

## Tests

```bash
cd backend && mvn test
```
