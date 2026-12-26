# DevOnDeck Mobile (Flutter)

Application mobile DevOnDeck développée avec Flutter.
Elle utilise le backend Spring Boot commun aux applications Web et Mobile.

## Fonctionnalités

### Authentification
- Connexion avec JWT.
- Inscription développeur.
- Inscription organisation.
- Navigation selon le rôle de l'utilisateur.

### Espace Développeur
- Création du profil.
- Consultation des offres.
- Consultation et suivi des candidatures.
- Recherche et matching.
- Messagerie et notifications.

### Espace Organisation
- Gestion des offres.
- Consultation des candidatures reçues.
- Recherche de développeurs.
- Matching et messagerie.

### Espace Administrateur
- Consultation des comptes développeurs et organisations.
- Suspension et réactivation des comptes.
- Consultation et gestion des offres.
- Fermeture et suppression des offres selon les règles métier.
- Consultation des statistiques générales.

## Architecture du projet

| Dossier | Description |
|---|---|
| lib/config | Configuration de l'API |
| lib/models | Modèles de données |
| lib/screens | Interfaces de l'application |
| lib/screens/admin | Interfaces administrateur |
| lib/services | Services API et communication backend |
| lib/theme | Thème graphique |
| lib/widgets | Composants réutilisables |
| assets | Logos et ressources graphiques |
| test | Tests automatisés |

## Backend

Le backend Spring Boot doit être démarré avant l'application mobile.

URL API par défaut :
`http://localhost:8081`

Principales routes administrateur :
- GET `/api/admin/comptes`
- PATCH `/api/admin/comptes/{id}/statut`
- GET `/api/admin/offres`
- PATCH `/api/admin/offres/{id}/statut`
- DELETE `/api/admin/offres/{id}`
- GET `/api/admin/statistiques`

Les routes administrateur nécessitent une authentification avec un compte ayant le rôle ADMINISTRATEUR.

## Installation et lancement

Récupérer les dépendances :

```bash
flutter pub get
```

### Chrome / Windows

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8081
```

### Émulateur Android

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8081
```

### Téléphone Android réel

Remplacer `192.168.1.20` par l'adresse IP locale du PC :

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8081
```

## Mode démonstration

Pour lancer l'application sans connexion au backend :

```bash
flutter run -d chrome --dart-define=DEMO_MODE=true
```

Le mode démonstration utilise des données fictives.

## Vérification du projet

Analyser le code :

```bash
flutter analyze
```

Exécuter les tests :

```bash
flutter test
```
