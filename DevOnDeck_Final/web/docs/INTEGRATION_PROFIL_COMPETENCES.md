# Intégration Profil & Compétences — DevOnDeck

Cette version conserve l’architecture du projet principal : Spring Boot, PostgreSQL, React/TypeScript, Flutter et authentification JWT. Les écrans et comportements du profil de l’ancien projet ont été adaptés au modèle `Utilisateur` / `ProfilDeveloppeur`.

## Parcours conservé

1. Inscription du compte développeur (`/inscription`) — inchangée.
2. Création du profil depuis l’espace développeur — `POST /profil`.
3. Consultation et préremplissage des informations existantes — `GET /profil`.
4. Modification du profil — `PUT /profil`.

Le profil reste distinct du compte. Aucun changement n’est apporté au login, au JWT ou aux inscriptions organisation/développeur.

## Fonctionnalités profil intégrées

- Informations personnelles : prénom, nom, titre professionnel et ville.
- Portfolio / GitHub.
- Description (2000 caractères maximum) et biographie (500 caractères maximum).
- Compétences principales : sélection parmi les langages proposés, 5 maximum, doublons refusés côté serveur.
- Compétences supplémentaires : ajout et suppression dans le formulaire.
- Aperçu du profil et préremplissage pour modifier un profil déjà enregistré.

## Contrat API unifié

Toutes les routes utilisent le JWT du compte connecté. Aucun `userId` n’est envoyé par le Web ou le Mobile.

| Méthode | Route | Rôle |
|---|---|---|
| GET | `/profil` | Lire le profil du développeur connecté (404 s’il n’existe pas encore) |
| POST | `/profil` | Créer le profil après l’inscription du compte |
| PUT | `/profil` | Modifier le profil existant |

Les compétences sont envoyées dans le même objet JSON que le profil via `competencesPrincipales` et `competencesSupplementaires`. Elles sont stockées avec le profil dans le modèle courant pour garder un contrat identique entre Web et Mobile. Les anciennes routes basées sur un identifiant (`/api/profil/{userId}/main-skills` et `/api/users/{id}/skills`) ne sont pas réutilisées, car elles ne correspondent pas au modèle JWT du projet principal. Un script facultatif `backend/database/migrations/2026-12-05_import_legacy_profile_skills.sql` permet de reprendre les données de l’ancienne base si les anciennes tables sont présentes dans la même base PostgreSQL ; la correspondance se fait par e-mail et les comptes sans correspondance sont ignorés.

## Fichiers principaux adaptés

- Backend : `ProfilDeveloppeur`, `ProfilRequest`, `ProfilResponse`, `ProfilService`.
- Web : `CreationProfil.tsx`, `profileValidation.ts`, styles du profil et `profileService.ts` existant.
- Mobile : `developer_profile.dart`, `profile_service.dart`, `create_profile_screen.dart`.

## Vérifications à effectuer sur le poste de développement

L’environnement de préparation ne contient pas Maven, Flutter/Dart ni les dépendances npm installées. Après extraction :

- Backend : `cd backend` puis `./mvnw test` (Windows : `mvnw.cmd test`).
- Web : `cd web/frontend`, `npm install --legacy-peer-deps`, puis `npm run build`.
- Mobile : `cd mobile`, `flutter pub get`, puis `flutter analyze` et `flutter test`.
