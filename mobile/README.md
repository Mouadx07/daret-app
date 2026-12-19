# Daret : application mobile

Application Flutter de Daret (Android, iOS et Web), en français. Elle consomme l'API REST du dossier `backend/`.

Version : **1.0.0**

---

## Fonctionnalités

| Écran | Route | Contenu |
|---|---|---|
| Connexion, inscription | `/login`, `/register` | Carte Majorelle avec motif zellige, validation en ligne, affichage du mot de passe |
| Accueil | `/` | Prochaine cotisation, darets avec mini-cadran, raccourcis « Créer » et « Rejoindre » |
| Mes darets | `/darets` | Recherche, filtres, pagination |
| Création, modification | `/darets/new`, `/darets/:id/edit` | Formulaire groupé avec aperçu en direct de la cagnotte et du calendrier |
| Partage du code | `/darets/share/:id` | Code d'invitation, QR code, copie et partage |
| Rejoindre | `/darets/join` | Saisie du code d'invitation |
| Détail d'une daret | `/darets/:id` | Cadran de passage, « Votre tour », collecte du tour, onglets Membres / Tours / Cotisations |
| Gestion des membres | `/darets/:id/members` | Validation, suspension, retrait |
| Ordre de passage | `/darets/:id/order` | Tirage au sort animé ou glisser-déposer |
| Paiement | `/pay` | Récapitulatif, avertissement de retard, glisser pour payer, animation de succès |
| Reçu | `/receipt/:id` | Code du reçu, QR code, export PDF |
| Vérification | `/receipt/verify` | Scan du QR code ou saisie manuelle |
| Mes cotisations | `/contributions` | Historique filtrable |
| Tableau de bord | `/dashboard` | Score de fiabilité, totaux, graphique mensuel |
| Notifications | `/notifications` | Regroupées par période, non-lues signalées |
| Profil | `/profile` | Informations, mot de passe, thème, déconnexion |
| Administration | `/admin` | Statistiques, comptes, darets, signalements |

---

## Stack

| Besoin | Package |
|---|---|
| État | `flutter_riverpod` |
| Navigation | `go_router` |
| HTTP | `dio` (intercepteur JWT, déconnexion sur 401) |
| Jeton | `flutter_secure_storage` |
| Préférences (thème) | `shared_preferences` |
| QR code | `qr_flutter`, `mobile_scanner` |
| Reçu PDF | `pdf`, `printing` |
| Graphique | `fl_chart` |
| Dates en français | `flutter_localizations`, `intl` |

Les polices **Bricolage Grotesque** (titres, montants) et **Manrope** (interface) sont embarquées dans `assets/fonts/` avec leur licence OFL.

---

## Architecture

```
lib/
├── main.dart, app.dart     point d'entrée, MaterialApp.router, thème
├── core/
│   ├── api_client.dart       client Dio et intercepteur JWT
│   ├── api_error.dart        messages d'erreur de l'API
│   ├── config.dart           adresse de l'API (--dart-define=API_URL)
│   ├── router.dart           routes GoRouter et redirections de session
│   ├── theme.dart            thème « Majorelle » clair et sombre (AppColors)
│   ├── settings_controller.dart  choix du thème mémorisé
│   ├── token_storage.dart    stockage sécurisé du jeton
│   └── format.dart           montants (5 000 MAD) et dates
├── shared/                 composants réutilisables
│   ├── daret_dial.dart       cadran de passage (écran de détail)
│   ├── mini_dial.dart        mini-cadran (listes)
│   ├── buttons.dart          bouton d'action, tuiles, bouton sur fond Majorelle
│   ├── slide_to_confirm.dart glisser pour payer
│   ├── segment_bar.dart, status.dart, amount_text.dart, ticket_card.dart, …
│   └── scaffold_with_nav.dart barre de navigation (Accueil, Tableau, Alertes, Profil)
└── features/
    ├── auth/               démarrage, connexion, inscription, session
    ├── home/               accueil, tableau de bord
    ├── darets/             liste, création, détail, membres, ordre, paiement, reçus
    ├── notifications/      centre de notifications, « C'est votre tour »
    └── profile/            profil, administration
```

Principes :
- **Un fournisseur Riverpod par ressource** ; après une action (paiement, validation, tirage), les fournisseurs concernés sont invalidés pour rafraîchir l'interface.
- **Un seul point d'accès à l'API** : `features/darets/darets_repository.dart`.
- **Thème centralisé** : toutes les couleurs viennent de `context.colors` (extension `AppColors`), en clair comme en sombre. Le thème suit le système par défaut.
- **États homogènes** : squelette de chargement, vue d'erreur avec « Réessayer » et état vide sur chaque écran.

---

## Lancement

Le serveur doit être démarré (`docker compose up --build` à la racine du dépôt).

```bash
flutter pub get

# Navigateur
flutter run -d chrome --web-port 5000 --dart-define=API_URL=http://localhost:8080/api/v1

# Émulateur Android (API sur 10.0.2.2:8080 par défaut)
flutter run

# Téléphone réel sur le même réseau
flutter run --dart-define=API_URL=http://IP_DU_PC:8080/api/v1
```

Pour les comptes de démonstration, voir le [README principal](../README.md#données-et-comptes-de-démonstration).

---

## Qualité

```bash
flutter analyze   # aucune erreur ni avertissement
flutter test
```

Les tests couvrent la lecture des modèles JSON, la correspondance entre statuts et libellés, les composants partagés (cadran et position « Vous ») et le rendu des écrans principaux.
