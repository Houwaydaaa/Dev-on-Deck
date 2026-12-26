# DevOnDeck — projet fusionné

Ce dossier contient une seule version cohérente de DevOnDeck :

- `web/frontend` : application Web React + TypeScript + TanStack Router ;
- `backend` : API Spring Boot + PostgreSQL + authentification JWT ;
- `mobile` : application Flutter.

## Parcours développeur conservé

1. Inscription du compte développeur.
2. Connexion et récupération du JWT.
3. Création du profil développeur séparément du compte (`POST /profil`).
4. Consultation du profil (`GET /profil`).
5. Modification du profil (`PUT /profil`).

Le profil et les compétences sont associés au compte identifié par le JWT. Le Web et le Mobile utilisent le même contrat JSON. Les compétences principales sont limitées à cinq et validées aussi côté serveur ; les compétences supplémentaires peuvent être ajoutées et supprimées.

## Démarrage

Consulter `web/README.md` pour la configuration détaillée. En résumé :

- Backend : configurer PostgreSQL et les variables d'environnement à partir de `backend/.env.example`, puis lancer `mvnw.cmd spring-boot:run` depuis `backend` sous Windows.
- Web : lancer `npm install` puis `npm run dev` depuis `web/frontend`.
- Mobile : lancer `flutter pub get` puis `flutter run` depuis `mobile`.

## Documentation de fusion

- `web/docs/INTEGRATION.md` : architecture globale et fonctionnalités réunies.
- `web/docs/INTEGRATION_PROFIL_COMPETENCES.md` : intégration détaillée du profil et des compétences.
- `backend/database/migrations/2026-12-05_import_legacy_profile_skills.sql` : migration facultative des anciennes données de compétences, à examiner et sauvegarder avant exécution.

## État des vérifications

Les fichiers et les liens entre les trois parties ont été inspectés. Les builds automatisés n'ont pas pu être exécutés dans l'environnement de préparation : les dépendances npm ne sont pas installées, Flutter/Dart ne sont pas disponibles et le wrapper Maven ne peut pas télécharger Maven depuis cet environnement. Il faudra donc lancer les commandes de vérification sur le poste de développement après installation des dépendances.
