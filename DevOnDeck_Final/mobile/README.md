# DevOnDeck Mobile (Flutter)

Application mobile DevOnDeck : inscription, connexion JWT, espaces par rôle et profil développeur.
Elle utilise le même backend Spring Boot que le site web (`../web/backend`) et la même charte
graphique (palette de `Projet_DevOnDeck`).

## Écrans

| Écran | Fichier |
|---|---|
| Connexion (`POST /api/auth/login`) | `lib/screens/login_screen.dart` |
| Inscription développeur (`POST /inscription/developpeur`) | `lib/screens/inscription_developpeur_screen.dart` |
| Inscription organisation (`POST /inscription/organisation`) | `lib/screens/inscription_organisation_screen.dart` |
| Espaces développeur / organisation / administrateur | `lib/screens/role_home_screen.dart` |
| Offres d'emploi (`GET /api/job-offers`) | `lib/screens/offers_screen.dart`, `offer_details_screen.dart` |
| Création du profil développeur (`POST /profil`, JWT) | `lib/screens/create_profile_screen.dart` |

## Lancer

Démarrer d'abord le backend (voir `../README.md`), puis :

```bash
flutter pub get
# Chrome / Windows / iOS simulateur
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8080
# Émulateur Android (10.0.2.2 = le PC) : valeur par défaut
flutter run
# Téléphone réel : l'adresse IP du PC
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8080
```

Sous Windows, `lancer_web.bat` ouvre l'application dans Chrome.

### Mode démonstration (sans backend)

```bash
flutter run -d chrome --dart-define=DEMO_MODE=true
```

La page de connexion affiche alors, sous le formulaire, trois boutons « Tester : … » qui ouvrent
chaque espace avec des données fictives ; le profil n'est pas enregistré.

## Tests

```bash
flutter analyze
flutter test
```
