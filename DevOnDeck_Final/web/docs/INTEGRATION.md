# Fusion des dossiers — ce qui vient d'où, ce qui a changé

## Sources fusionnées

| Dossier d'origine | Repris dans |
|---|---|
| `Dev-on-Deck_organise` — backend d'authentification (JWT, liste noire, 401, CORS) | `backend` (`JwtService`, `JwtAuthenticationFilter`, `SecurityConfig`, `AuthController`) |
| `Projet_DevOnDeck` — inscriptions développeur / organisation (backend, React, Flutter) | `backend` (entités, `InscriptionService`), `web/frontend/.../auth`, `mobile/lib/screens/inscription_*` |
| `DevOnDeck_Web` — espaces par rôle, menus, profil développeur (React) | `web/frontend` (base de l'application) |
| `DevOnDeck_Mobile_Connexion_SpringBoot_TestLocal` — mobile Flutter (la plus complète des deux versions mobiles) | `mobile/` |
| `DevOnDeck_Mobile (2)` | Remplacé par la version TestLocal (identique + mode test) |

## Ajout : rubrique « Rechercher des offres » (dossier `devondeck`)

| Dossier d'origine | Repris dans |
|---|---|
| `devondeck/dev-on-deck-frontend` (React JSX : liste, recherche, pagination, détail) | `web/frontend/src/features/devondeck/offres/` (TypeScript), routes `/developpeur/offres` et `/developpeur/offres/$id` |
| `devondeck/flutter` (écrans `offers_screen`, `offer_details_screen`) | `mobile/lib/screens/offers_screen.dart`, `offer_details_screen.dart`, `models/offer.dart`, `services/offer_service.dart` |
| `devondeck/dev-on-deck-backend` (squelette Spring Boot vide, sans API d'offres) | non repris : remplacé par `OffreEmploi*` dans `backend` |

- Le backend n'implémentait pas `/api/job-offers` alors que le web et le mobile l'appelaient : il est maintenant fourni
  (`GET /api/job-offers?page&size` et `GET /api/job-offers/{id}`, JWT requis). Les 12 offres de `offers.js` sont insérées
  au premier démarrage si la table `offre_emploi` est vide.
- Les écrans d'offres utilisent la charte violet/corail (plus l'ancienne palette) et sont ouverts depuis le menu du développeur
  (web : « Rechercher des offres » ; mobile : onglet « Offres »). Le mode démonstration fonctionne sans backend.
- Non repris : le `Navbar` de l'ancien React (remplacé par la barre latérale), `react-router-dom` (remplacé par TanStack Router),
  les dossiers générés (`target/`, `node_modules/`, `.dart_tool/`, `build/`, `.idea/`) et le fichier vide `offer_card.dart`.
- Le bouton « Postuler » est désactivé : la route `/offers/:id/apply` n'existait pas dans l'ancien projet.
- Non vérifié par exécution : ni le backend (Maven absent), ni le mobile (Flutter absent), ni `npm test` / `tsc` du web
  (pas de `node_modules`). `routeTree.gen.ts` a été mis à jour à la main ; Vite le régénère de toute façon à `npm run dev`.

## Comment le travail est relié

1. **Un seul modèle de compte** : `utilisateur` (email, hash BCrypt, **rôle**) + `developpeur` / `organisation` (héritage JOINED) + `gouvernorat`. Remplace l'ancienne table `users` (fullName/role) du backend d'authentification.
2. **Inscription → connexion → espace** : l'inscription crée le compte avec son rôle ; `POST /api/auth/login` renvoie `{token, user}` avec ce rôle ; le web (`getHomePath`) et le mobile (`RoleHomeScreen`) ouvrent l'espace correspondant.
3. **Profil développeur** : le web et le mobile appelaient `/profil` mais aucun backend ne l'implémentait. Il est maintenant fourni (`ProfilController`), identifié par le JWT.
4. **Session web** : le token est conservé (« Se souvenir de moi » = localStorage, sinon sessionStorage), vérifié via `GET /api/auth/me`, révoqué à la déconnexion.

## Corrections faites pendant la fusion

- Le mobile appelait `/auth/login` alors que le backend exposait `/api/auth/login` : aligné.
- Le web appelait `GET /me` avec cookie de session : remplacé par JWT `Bearer` + `/api/auth/me`.
- La colonne `role` (NOT NULL) existait en SQL mais pas dans l'entité Java d'inscription : ajoutée.
- Erreurs de validation (`@Valid`) renvoyées sans `message` : toutes les erreurs ont maintenant `{message, fieldErrors}`.
- « Gouvernorat introuvable » renvoyait 409 : maintenant 400 ; 409 est réservé à l'e-mail déjà utilisé.
- E-mails normalisés (minuscules) à l'inscription et à la connexion.
- CORS : tout `localhost:*` en développement (les ports de Vite/Flutter Web changent), configurable via `CORS_ORIGINS`.
- Mot de passe de base et clé JWT : variables d'environnement (plus de `admin` en clair).

## Style

Toute l'interface suit la charte de `Projet_DevOnDeck`. La page de connexion (web et mobile) utilise
la même mise en page que les inscriptions (panneau violet + formulaire sur fond lavande) ; l'ancien
style bleu (`Login.css`, `Navbar.css`) a été supprimé. Les tableaux de bord, le menu latéral, les boutons
et les champs ont été recolorés avec la même palette (voir `web/README.md`).

## Éléments volontairement retirés ou non repris

- `POST /api/auth/register` (nom complet + rôle) : remplacé par les deux inscriptions complètes.
- Lien « Mot de passe oublié » du login : la page n'existait pas.
- Mode test mobile `PROFILE_API_TEST` / `TEST_USER_ID` (API provisoire non sécurisée) : remplacé par la vraie connexion.
- Dossiers générés (`target/`, `.gradle/`, `local.properties`, `.idea/`, `node_modules/`).

## À savoir / limites

- Le **backend n'a pas pu être compilé ni démarré** dans l'environnement de préparation (Maven n'a pas pu être téléchargé et PostgreSQL n'est pas configuré). Le **mobile** n'a pas été compilé (Flutter/Dart absents). Le **frontend web** n'a pas pu être construit ni testé ici (dépendances npm absentes).
- Spring Boot 4.1.2 / Java 21 (versions du backend d'authentification).
- La liste noire des tokens est en mémoire (perdue au redémarrage), comme dans l'original.
- Les rubriques offres / candidatures / statistiques restent des maquettes (comme dans `DevOnDeck_Web`).
- Police Sora : chargée sur le web ; le mobile utilise la police système.
