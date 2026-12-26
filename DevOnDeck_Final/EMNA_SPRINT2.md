# DevOnDeck — Contribution d’Emna Turki, Sprint 2

Cette copie part du dossier transmis après le Sprint 1 et conserve les modules existants. Les ajouts restent dans les couches déjà employées en cours : Entity / Repository / DTO / Service / Controller pour Spring Boot ; composants React avec useState, useEffect et services fetch ; modèles, services HTTP et StatefulWidget pour Flutter. Aucun changement de technologie ni de dépôt Git n'est nécessaire.

## User Stories concernées

| US | Réalisation dans le code |
| --- | --- |
| US-28 | Entité message privé, envoi par une organisation, historique web/mobile, réponse du développeur après ouverture de la conversation, notification de réception et actualisation toutes les 10 secondes. Le contenu est validé, borné et affiché en texte. |
| US-29 | Notification manuelle depuis le profil d'un développeur, API POST /api/notifications, contrôle de rôle et anti-spam (10 tentatives/minute par organisation, 1/minute pour la même paire), réutilisation de Firebase. |
| US-30 | Boîte de réception, conversation, état lu/non lu, notifications web/mobile. |
| US-39 | Validation de mot de passe sur les 3 couches, BCrypt existant, JWT d'une heure renouvelable avant expiration ; limitation des connexions ; jeton mobile conservé uniquement en mémoire. Option HTTPS côté serveur ; clé JWT de développement aléatoire si JWT_SECRET absent. |
| US-40 | Règles Spring Security par rôle, contrôle d'appartenance des messages, notifications et données existantes, menus adaptés et correction de la garde de la page d'accueil administrateur, erreurs 401/403. |

### Règles de droits

| Action | Visiteur | Développeur | Organisation | Administrateur |
| --- | --- | --- | --- | --- |
| Consulter les offres publiques | Oui | Oui | Oui | Oui |
| S'inscrire et se connecter | Oui | Oui | Oui | Oui |
| Modifier son profil développeur / candidater | Non | Oui (son compte) | Non | Non |
| Publier/modifier ses offres, consulter leurs candidatures et changer leur statut | Non | Non | Oui (ses offres) | Non |
| Rechercher les profils développeurs | Non | Non | Oui | Non |
| Commencer une conversation | Non | Non | Oui (vers un développeur) | Non |
| Répondre à une organisation ayant ouvert une conversation | Non | Oui | Non applicable | Non |
| Lire ses propres messages et notifications | Non | Oui | Oui | Non |
| Envoyer une notification manuelle | Non | Non | Oui (vers un développeur) | Non |
| Accéder à l'espace administrateur | Non | Non | Non | Oui |

Les futures API administrateur restent à développer par le membre responsable. Les droits de propriété existants dans les services d'offres, candidatures et profils sont conservés.

## Mise en route

1. Décompresser le dossier complet. Ne pas remplacer le projet d'origine avant sauvegarde.
2. Démarrer PostgreSQL avec la base et les variables de connexion de votre installation. Le backend utilise le port 8081 par défaut. `ddl-auto=update` crée la nouvelle table `message_prive` sans supprimer les anciennes données. Le script SQL alternatif figure dans `backend/database/migrations/2026-12-18-message-prive.sql`.
3. Dans `backend`, sur Windows : `mvnw.cmd spring-boot:run`. Test : `mvnw.cmd test`.
4. Dans `web/frontend`, exécuter `npm ci`, puis `npm run dev`. Pour compiler : `npm run build`. Tests : `npm test`.
5. Dans `mobile`, exécuter `flutter pub get`, puis `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8081` (émulateur Android ; utiliser l'adresse adaptée sur un téléphone). Tests : `flutter test`, analyse : `flutter analyze`.
6. Configurer Firebase comme dans le projet d'origine si les notifications push sont nécessaires. Ne pas ajouter de fichier de compte de service privé au Git.

Pour les nouveaux comptes : minimum 8 caractères, une majuscule, une minuscule, un chiffre ; maximum 72 octets pour BCrypt. Les comptes antérieurs conservent leurs mots de passe existants.

## Vérifications à faire ensemble avant la soutenance

- [ ] Créer ou connecter un développeur et une organisation ; créer un profil développeur.
- [ ] Depuis l'organisation, ouvrir le profil développeur, envoyer « Bonjour ».
- [ ] Sur le compte développeur, vérifier la notification, l'historique et le marquage comme lu ; répondre.
- [ ] Sur le compte organisation, retrouver la réponse. Vérifier de même sur mobile.
- [ ] Depuis le profil, envoyer une notification manuelle ; vérifier sa réception. Répéter immédiatement pour confirmer l'erreur 429.
- [ ] Tester un compte tiers : il ne doit ni retrouver ni marquer comme lu les messages privés d'autrui.
- [ ] Vérifier qu'un compte développeur ne peut pas accéder aux offres privées ou à la publication organisation, et qu'un visiteur ne peut pas appeler les API privées.
- [ ] Tester l'accueil administrateur avec un compte administrateur et la redirection pour les autres rôles.
- [ ] Tester cinq tentatives de connexion incorrectes puis le refus 429 ; utiliser un compte de test distinct.
- [ ] Vérifier qu'un jeton renouvelé est accepté et que l'ancien est rejeté.
- [ ] Vérifier les nouvelles inscriptions, puis les fonctionnalités déjà développées par Sara et Houwayda.

## Vérifications effectuées ici

- Analyse syntaxique des 77 fichiers Java par le compilateur Java : aucune erreur de syntaxe détectée. Ce n'est pas une compilation avec Spring Boot ni une vérification des imports.
- 8 assertions exécutées sur la validation TypeScript des mots de passe : réussies.
- Test isolé du limiteur Java : blocage, remise à zéro, expiration réussis.
- Tests JUnit de communication et sécurité ajoutés, tests Vitest actualisés, test Dart du modèle ajouté.
- La compilation Maven et les tests Spring n'ont pas pu être lancés : téléchargement Maven indisponible dans cet environnement. NPM ne disposait pas des dépendances dans son cache et Flutter n'était pas installé. Aucun test réel de PostgreSQL, Firebase, React ou Flutter de bout en bout n'a donc été effectué.

## Limites et décisions

- Les messages sont actualisés périodiquement (pas de connexion WebSocket). Le push réutilise Firebase ; son fonctionnement doit être testé avec la configuration réelle.
- HTTPS n'est pas activé sur l'environnement local de TP. Pour un déploiement, configurer le serveur TLS (ou un reverse proxy de confiance), définir `APP_REQUIRE_HTTPS=true` et les URL HTTPS côté web/mobile. Utiliser un `JWT_SECRET` fort, privé, et persistant. Ne jamais désactiver la validation TLS. Le certificate pinning et la biométrie ne sont pas implémentés, faute de domaine/certificat et de configuration de production.
- La limitation des tentatives et la liste noire des JWT restent en mémoire du serveur ; elles sont perdues au redémarrage. Pour de la production, les rendre persistantes et partagées. Le renouvellement utilise le JWT encore valide, sans jeton de rafraîchissement persistant. Sur mobile, aucun jeton n'est écrit en stockage persistant. Le web conserve le mécanisme de session existant (localStorage/sessionStorage), à revoir en production.
- Les dépendances installées, builds, caches et journaux sont retirés du ZIP afin que chaque membre puisse reconstruire le projet à partir des sources. La configuration Firebase client existante est conservée.
- Les User Stories assignées aux autres membres restent leur responsabilité. Ne marquer les tâches de cette contribution « terminées » dans le suivi qu'après validation des tests sur le projet réel.
