# Corrections apportées au projet DevOnDeck

## À faire avant de lancer le backend
Définir deux variables d'environnement :
- `DB_PASSWORD` : mot de passe PostgreSQL
- `JWT_SECRET`  : clé secrète d'au moins 32 caractères (l'ancienne clé était écrite dans le code : en choisir une NOUVELLE)

## Bugs corrigés

| # | Fichier | Problème | Correction |
|---|---------|----------|------------|
| 1 | React `App.jsx` | `<Login />` affiché en permanence, même connecté | Login OU Navbar + page d'accueil |
| 2 | React `Login.jsx` | `response.json()` plante sur les erreurs (le backend renvoie du texte) -> faux "Connection error" | Lecture en texte puis parsing JSON sécurisé |
| 3 | React `Login.jsx` | Message "Login successful" affiché comme une erreur | Supprimé |
| 4 | React `App.jsx` | Token expiré considéré comme session valide | Vérification de la date `exp` du JWT |
| 5 | Flutter `main.dart` | `localhost` inaccessible depuis l'émulateur Android | `10.0.2.2` sur Android |
| 6 | Flutter `main.dart` | Carte de login `width: 420` -> débordement sur petits écrans | `maxWidth: 420` |
| 7 | Flutter `main.dart` | Toute erreur serveur affichée "Email ou mot de passe incorrect" ; pas de timeout ; `setState` après `dispose` | Gestion 401/400/autre, timeout 10 s, tests `mounted` |
| 8 | Android manifestes | Permission INTERNET absente en release ; HTTP bloqué (Android 9+) | Permission ajoutée ; HTTP autorisé en debug uniquement |
| 9 | Spring `SecurityConfig` | Filtre JWT déclaré en `@Bean` -> exécuté 2 fois / contexte d'authentification écrasé | Filtre créé dans la chaîne de sécurité |
| 10 | Spring `SecurityConfig` | Requêtes non authentifiées -> 403 | 401 (`HttpStatusEntryPoint`) |
| 11 | Spring `JwtService` | Clé secrète en dur dans le code, `jwt.secret` ignoré | Lecture de `${JWT_SECRET}` |
| 12 | Spring `TokenBlacklistService` | Fuite mémoire (tokens jamais purgés) | Purge des tokens expirés |
| 13 | Spring `AuthController` | Emails sensibles à la casse ; `@CrossOrigin` doublon de la config globale ; `toUpperCase()` dépendant de la locale | Email normalisé, doublon retiré, `Locale.ROOT` |
| 14 | `application.properties` / `pom.xml` | Dialecte Hibernate déprécié, `open-in-view` actif, balises XML vides | Nettoyés |

## Points non modifiés (à envisager)
- Validation du format email / longueur du mot de passe à l'inscription (`@Valid`).
- Exceptions personnalisées au lieu de comparer des messages d'erreur.
- Liens `/register` et `/forgot-password` du login React : pages inexistantes.
- Flutter : ouvrir directement l'accueil si un token valide est déjà stocké.
- Interface mélangeant anglais et français.
- `DemoApplicationTests` exige PostgreSQL + les variables d'environnement pour passer.
- Liste noire des tokens en mémoire : perdue au redémarrage du serveur.
- Production : HTTPS obligatoire.
- Le zip d'origine contenait `target/` (jar de 60 Mo), `.gradle/` et `local.properties` : à exclure via `.gitignore`. Ils ne sont pas dans la version corrigée.
