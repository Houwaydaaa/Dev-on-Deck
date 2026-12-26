# DevOnDeck - Backend

API REST de DevOnDeck développée avec Spring Boot.

## 1. Prérequis

- Java JDK 17 ou version compatible.
- PostgreSQL.
- Une base de données PostgreSQL nommée devondeck.
- Maven Wrapper fourni avec le projet.

## 2. Configuration

Variables obligatoires :

- DB_PASSWORD : mot de passe PostgreSQL.
- JWT_SECRET : clé JWT stable contenant au minimum 32 octets en UTF-8.

Variables facultatives :

- DB_URL : URL de la base PostgreSQL.
- DB_USER : utilisateur PostgreSQL (postgres par défaut).
- SERVER_PORT : port du serveur (8081 par défaut).
- CORS_ORIGINS : origines autorisées pour le frontend.
- ADMIN_EMAIL : email administrateur si nécessaire.
- ADMIN_PASSWORD : mot de passe administrateur si nécessaire.

### Configuration Windows PowerShell

Avant chaque lancement :

    $env:DB_PASSWORD = Read-Host "Mot de passe PostgreSQL"
    $env:JWT_SECRET = Read-Host "Clé JWT stable (minimum 32 octets)"

La clé JWT doit rester identique entre les redémarrages du backend.

Chaque collègue doit utiliser ses propres identifiants et sa propre clé.

Ne jamais partager de vrais mots de passe ou clés secrètes.

Attention : .env.example est un modèle. Spring Boot ne charge pas automatiquement les variables depuis ce fichier.

## 3. Lancer le backend

Depuis le dossier backend :

    .\mvnw.cmd spring-boot:run

Adresse par défaut :

    http://localhost:8081

## 4. Exécuter les tests

    .\mvnw.cmd test

Les tests couvrent notamment les communications, les tokens JWT et le matching.

## 5. Base de données

Configuration :

    src/main/resources/application.properties

Le projet utilise Hibernate avec ddl-auto=update.

Scripts SQL :

- database/schema.sql
- database/migrations/

Les migrations SQL ne sont pas exécutées automatiquement. Leur application doit être effectuée manuellement lorsque nécessaire.

## 6. Sécurité

- Ne jamais ajouter de vrais secrets au projet.
- Ne jamais partager un fichier .env contenant des secrets.
- Utiliser une clé JWT stable d'au moins 32 octets UTF-8.
- Chaque environnement doit avoir ses propres identifiants.

## 7. Structure

    backend/
    ├── database/
    │   ├── migrations/
    │   └── schema.sql
    ├── src/
    │   ├── main/
    │   └── test/
    ├── .env.example
    ├── .gitignore
    ├── mvnw
    ├── mvnw.cmd
    ├── pom.xml
    └── README.md

## 8. Commandes utiles

Vérifier Java :

    java -version

Nettoyer et compiler :

    .\mvnw.cmd clean compile

Exécuter les tests :

    .\mvnw.cmd test

Démarrer le backend :

    .\mvnw.cmd spring-boot:run