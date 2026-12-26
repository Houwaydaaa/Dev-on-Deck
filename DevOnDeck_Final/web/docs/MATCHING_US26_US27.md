# Matching profils / offres — US-26 et US-27 (Sprint 2)

Réalisé par Lamis Ben Said.

## Principe

Une organisation choisit une de ses offres. DevOnDeck compare les compétences demandées par l'offre avec celles de chaque développeur, puis affiche le pourcentage de matching, les compétences possédées et manquantes, et le classement des développeurs.

## Formule

```
pourcentage = (compétences communes ÷ compétences requises) × 100
```

Résultat arrondi à l'entier le plus proche. Exemple : offre `Java, Spring Boot, React, SQL, Docker` ; un développeur qui en possède 4 obtient 4 ÷ 5 × 100 = **80 %**.

## Règles

- La casse, les accents et les doublons sont ignorés (`JAVA` = `java` = `Java`).
- Offre sans compétence : pas de division par zéro, le résultat est 0 % avec un message explicatif.
- Classement par pourcentage décroissant ; égalité = même rang (1, 1, 3), puis ordre alphabétique.
- Réservé aux organisations ; l'offre doit appartenir à l'organisation connectée (sinon erreur 403).

## API

- `GET /api/matching?offre={id}&developpeur={id}` — matching d'un développeur (US-26).
- `GET /api/matching/classement?offre={id}` — classement des développeurs (US-27).

## Interface

Page « Matching » du menu organisation (web et mobile) : sélecteur d'offres, cartes avec rang, avatar, jauge circulaire, barre de progression et badges de compétences, états de chargement, d'erreur et de liste vide.

## Tests

Web : `npm test` → 35 tests réussis. Backend : `.\mvnw.cmd test`. Mobile : `flutter test`.

## Fichiers

- **Backend** : `CalculateurMatching`, `MatchingService`, `MatchingController`, `ProfilMatchingRepository`, DTO `MatchingResponse` et `ClassementMatchingResponse`, tests `MatchingCalculatorTest` et `MatchingServiceTest`.
- **Web** : dossier `features/devondeck/matching/`, route `_app.organisation.matching.tsx`, tests `matching-utils.test.ts` et `matching-page.test.tsx`.
- **Mobile** : `matching_screen.dart`, `matching_widgets.dart`, `matching_service.dart`, `matching_result.dart` et trois fichiers de test.
- **Modifiés** : `SecurityConfig.java` (1 ligne), `navigation.ts` (1 ligne), `devondeck-rules.test.ts`, `routeTree.gen.ts` (généré), `role_home_screen.dart`, `main.dart` (Firebase désactivé sur le web pour tester dans Chrome).
