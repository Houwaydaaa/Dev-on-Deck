# Intégration du profil développeur (ancien projet → DevOnDeck)

## Architecture conservée

- Les comptes restent gérés par `Utilisateur` / `Developpeur` et les endpoints d'inscription et de connexion existants.
- Le profil est lié au compte authentifié par le JWT. Aucun `userId` fourni par le navigateur ou le mobile n'est utilisé pour lire ou modifier un profil.
- `POST /profil` crée le profil, `GET /profil` le consulte et `PUT /profil` le modifie.
- Le frontend Web et l'application Flutter utilisent le même contrat JSON.

## Fonctionnalités transférées

- Informations personnelles : prénom, nom, titre professionnel et ville.
- Portfolio / GitHub.
- Description (2000 caractères maximum) et biographie (500 caractères maximum).
- Jusqu'à cinq compétences principales, choisies dans la liste autorisée.
- Compétences supplémentaires ajoutables et supprimables.
- Consultation du profil enregistré et passage en mode modification sur le Web.
- Chargement du profil existant et choix POST/PUT sur mobile.

Les anciennes tables `users`, `skills`, `user_main_skills` et `additional_skills` ne sont pas recopiées dans le nouveau backend : les compétences sont stockées dans `profil_developpeur`, en cohérence avec le modèle actuel. Cela évite de réintroduire l'ancien `User` et les routes qui acceptaient un identifiant utilisateur arbitraire.

## Import des anciennes données

Le script `backend/database/migrations/2026-12-05_import_legacy_profile_skills.sql` est facultatif. Il est prévu uniquement si l'ancienne base et la nouvelle base sont réunies dans la même base PostgreSQL. Il associe les comptes par adresse e-mail et importe description, biographie et compétences. Sauvegarder la base avant son exécution.

## Vérifications

- Les validations Web contrôlent les limites et les doublons.
- Le backend revalide les cinq compétences principales et leur appartenance à la liste autorisée.
- Les requêtes mobile ajoutent le JWT aux appels GET, POST et PUT.
