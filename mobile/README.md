# Daret : application mobile Flutter

## Installation (une seule fois)

Les dossiers Android et iOS sont générés par Flutter ; ce dossier contient `pubspec.yaml` et `lib/`.

```bash
# depuis la racine du dépôt
flutter create --org ma.emsi --project-name daret_mobile mobile_tmp
cp -r mobile_tmp/android mobile_tmp/ios mobile_tmp/.metadata mobile/
rm -rf mobile_tmp
cd mobile && flutter pub get
```

Android uniquement (HTTP en développement) : dans `android/app/src/main/AndroidManifest.xml`,
ajouter l'attribut `android:usesCleartextTraffic="true"` à la balise `<application>`
et la permission `<uses-permission android:name="android.permission.INTERNET"/>` avant `<application>`.

## Lancer

Backend démarré (`docker compose up`), puis :

```bash
flutter run                                   # émulateur Android (API sur 10.0.2.2:8080)
flutter run --dart-define=API_URL=http://IP_DU_PC:8080/api/v1   # téléphone réel
```

## Structure

```
lib/
├── core/        config, client Dio (JWT), routeur GoRouter, thème, formats
├── shared/      barre de navigation, widgets communs
└── features/
    ├── auth/          connexion, inscription, session
    ├── home/          tableau de bord
    ├── darets/        liste, création, détail, ordre, cotisations, reçu QR
    ├── notifications/
    └── profile/
```

## Tests

```bash
flutter test
```
