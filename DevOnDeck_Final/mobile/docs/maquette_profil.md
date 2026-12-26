# US-08-T05 — Maquette mobile du profil développeur

L'écran reprend les couleurs et les champs du formulaire DevOnDeck Web.

## Écran

```text
┌──────────────────────────────────────┐
│ ☰  [Logo DevOnDeck]             [A]  │
├──────────────────────────────────────┤
│ ESPACE DÉVELOPPEUR / PROFIL          │
│ Mon profil                           │
│ Présentez-vous aux organisations...  │
│                                      │
│ ┌ Informations personnelles ───────┐ │
│ │ Prénom *                         │ │
│ │ Nom *                            │ │
│ │ Titre professionnel *            │ │
│ │ Ville *                          │ │
│ │ Portfolio / GitHub (facultatif)  │ │
│ │ Email du compte (lecture seule)  │ │
│ └──────────────────────────────────┘ │
│                                      │
│ ┌ APERÇU DU PROFIL ────────────────┐ │
│ │ Prénom Nom                       │ │
│ │ Titre professionnel              │ │
│ │ Ville et portfolio               │ │
│ └──────────────────────────────────┘ │
│                                      │
│ [       Enregistrer le profil      ] │
├──────────────────────────────────────┤
│ Accueil  Mon profil  Offres  Candid.  │
└──────────────────────────────────────┘
```

## Fonctionnement

Le formulaire contient quatre champs obligatoires et un lien facultatif. L'adresse e-mail provient du compte connecté et n'est pas envoyée dans le JSON du profil.

Les informations saisies actualisent l'aperçu en direct. `Form` et `TextFormField` affichent les erreurs avant enregistrement. En mode démonstration, aucune donnée n'est sauvegardée. En mode réel, `ProfileService` appelle `POST /profil` avec le JWT de la session.

Le menu de navigation mobile change selon le rôle. Seul un développeur a accès à cet écran.
