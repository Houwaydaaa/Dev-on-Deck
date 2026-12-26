# DevOnDeck — partie Web

| Dossier | Technologie | Rôle |
|---|---|---|
| `../backend/` | Spring Boot 4 + PostgreSQL + JWT | API : inscription, connexion, profil développeur |
| `frontend/` | React 19 + TanStack Router (Vite) | Connexion, inscriptions, espaces par rôle, profil |
| `docs/` | — | Schéma SQL, maquettes, diagrammes de conception, journal des corrections |

La partie mobile (`../mobile`) utilise **le même backend**.

## 1. Backend

Prérequis : Java 21, PostgreSQL (base `devondeck_db` créée vide).

```bash
cd ../backend
export DB_PASSWORD=...        # mot de passe PostgreSQL
export JWT_SECRET=...         # 32 caractères minimum
# Windows PowerShell : $env:DB_PASSWORD="..." ; $env:JWT_SECRET="..."
./mvnw spring-boot:run        # http://localhost:8081
```

Les tables sont créées automatiquement et les 24 gouvernorats insérés au démarrage.
Pour créer un compte administrateur : définir aussi `ADMIN_EMAIL` et `ADMIN_PASSWORD`.
Voir `../backend/.env.example` pour toutes les variables.

### API

| Méthode | Route | Accès | Rôle |
|---|---|---|---|
| POST | `/inscription/developpeur` | public | Crée un compte développeur |
| POST | `/inscription/organisation` | public | Crée un compte organisation |
| POST | `/api/auth/login` | public | Renvoie `{ token, user }` (user.role = DEVELOPPEUR / ORGANISATION / ADMINISTRATEUR) |
| GET | `/api/auth/me` | JWT | Compte lié au token |
| POST | `/api/auth/logout` | JWT | Révoque le token |
| GET | `/api/job-offers?page=0&size=5` | JWT | Offres d'emploi paginées (`content`, `totalPages`, `last`…) |
| GET | `/api/job-offers/{id}` | JWT | Détail d'une offre (404 si inconnue) |
| GET / POST / PUT | `/profil` | JWT développeur | Lire / créer (201, 409 si existant) / modifier le profil |

Toutes les erreurs ont la forme `{ "message": "...", "fieldErrors": { ... } }`.

## 2. Frontend

```bash
cd frontend
npm install --legacy-peer-deps
npm run dev          # http://localhost:3000
npm test             # tests unitaires
npm run build
```

Parcours : `/connexion`, `/inscription` (onglets Développeur / Organisation), puis redirection
vers `/developpeur`, `/organisation` ou `/administrateur` selon le rôle.

Variables (`frontend/.env.example`) : `VITE_API_BASE_URL` (défaut `http://localhost:8081`) et
`VITE_DEMO_MODE=true` pour le mode démonstration sans backend (sélecteur de rôle).

## Style

Toutes les feuilles CSS suivent la charte de `Projet_DevOnDeck` (`Inscription.module.css`) :
panneau violet `#2A1450 → #4A1F7A → #7B2D8E`, boutons dégradé `#5B2D8E → #C0394F`, fond `#F5F2F9`,
police Sora. Source unique : `frontend/src/features/devondeck/styles/projet-theme.css`
et `frontend/src/features/devondeck/auth/Inscription.module.css`.
