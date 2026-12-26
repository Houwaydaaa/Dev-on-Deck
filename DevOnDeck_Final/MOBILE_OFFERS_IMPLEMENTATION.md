# DevOnDeck Mobile — gestion des offres (US-13 à US-18)

La partie Flutter mobile a été complétée pour les fonctionnalités liées aux offres :

- Consultation de toutes les offres et de leurs détails (développeur).
- Recherche textuelle et filtres par type de contrat et mode de travail.
- Publication d'une offre (organisation).
- Consultation des offres de l'organisation connectée.
- Modification et suppression des offres de l'organisation.
- Transmission du JWT dans les appels API et gestion des erreurs HTTP courantes.

Les routes utilisées correspondent au contrôleur Spring Boot ` /api/job-offers ` :

- `GET /api/job-offers`
- `GET /api/job-offers/{id}`
- `POST /api/job-offers`
- `GET /api/job-offers/mes-offres`
- `PUT /api/job-offers/{id}`
- `DELETE /api/job-offers/{id}`

Le formulaire envoie les noms de propriétés attendus par `OffreEmploiRequest` (par exemple `titre`, `lieu`, `typeContrat`, `dateLimite`). Les dates sont envoyées au format ISO `yyyy-MM-dd`.

## Lancement

Depuis le dossier `mobile` :

```bash
flutter pub get
```

Pour un émulateur Android :

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8081
```

Pour Flutter Web / Chrome sur le même PC que le backend :

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8081
```

Adapte l'adresse si le backend utilise un autre port ou si tu testes sur un téléphone réel.

## Tests

Les tests du modèle d'offre et du service API sont dans `mobile/test/offer_model_test.dart` et `mobile/test/offer_service_test.dart`.

Pour lancer toute la suite depuis `mobile` :

```bash
flutter test
```

Le SDK Flutter n'étant pas installé dans l'environnement de préparation du ZIP, les tests Flutter n'ont pas pu être exécutés ici. Les fichiers ont été vérifiés statiquement, notamment les imports relatifs et la cohérence des routes et des noms de champs avec le backend fourni.

## Périmètre préservé

La connexion, la déconnexion, les candidatures (US-19) et les autres rubriques non demandées n'ont pas été modifiées fonctionnellement.
