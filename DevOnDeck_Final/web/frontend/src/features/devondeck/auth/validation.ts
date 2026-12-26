// Règles de validation des formulaires Connexion et Inscription (mêmes messages que Projet_DevOnDeck).
export const FORMAT_EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

export interface ValeursConnexion {
  email: string;
  motDePasse: string;
}
export type ErreursConnexion = Partial<Record<keyof ValeursConnexion, string>>;

export function validerConnexion(v: ValeursConnexion): ErreursConnexion {
  const e: ErreursConnexion = {};
  if (v.email.trim() === "") e.email = "Veuillez saisir votre adresse e-mail !";
  else if (!FORMAT_EMAIL.test(v.email.trim()))
    e.email = "Le format de l'adresse e-mail est invalide !";
  if (v.motDePasse === "") e.motDePasse = "Veuillez saisir votre mot de passe !";
  return e;
}

export interface ValeursDeveloppeur {
  prenom: string;
  nom: string;
  email: string;
  adresse: string;
  ville: string;
  region: string;
  motDePasse: string;
  confirmation: string;
}
export type ErreursDeveloppeur = Partial<Record<keyof ValeursDeveloppeur, string>>;

function verifierMotDePasse(
  e: { motDePasse?: string; confirmation?: string },
  motDePasse: string,
  confirmation: string,
) {
  if (motDePasse === "") e.motDePasse = "Veuillez saisir un mot de passe !";
  else if (motDePasse.length < 8)
    e.motDePasse = "Le mot de passe doit contenir au moins 8 caractères !";
  else if (!/[A-Z]/.test(motDePasse) || !/[a-z]/.test(motDePasse) || !/[0-9]/.test(motDePasse))
    e.motDePasse = "Une majuscule, une minuscule et un chiffre sont requis.";
  else if (new TextEncoder().encode(motDePasse).length > 72)
    e.motDePasse = "Le mot de passe dépasse 72 octets.";
  if (confirmation === "") e.confirmation = "Veuillez confirmer le mot de passe !";
  else if (confirmation !== motDePasse)
    e.confirmation = "Les deux mots de passe ne sont pas identiques !";
}

export function validerDeveloppeur(v: ValeursDeveloppeur): ErreursDeveloppeur {
  const e: ErreursDeveloppeur = {};
  if (v.prenom.trim() === "") e.prenom = "Veuillez saisir votre prénom !";
  if (v.nom.trim() === "") e.nom = "Veuillez saisir votre nom !";
  if (v.email.trim() === "") e.email = "Veuillez saisir votre adresse e-mail !";
  else if (!FORMAT_EMAIL.test(v.email.trim()))
    e.email = "Le format de l'adresse e-mail est invalide !";
  if (v.adresse.trim() === "") e.adresse = "Veuillez saisir votre adresse !";
  if (v.ville.trim() === "") e.ville = "Veuillez saisir votre ville !";
  if (v.region === "") e.region = "Veuillez choisir votre région !";
  verifierMotDePasse(e, v.motDePasse, v.confirmation);
  return e;
}

export interface ValeursOrganisation {
  nomOrganisation: string;
  prenomContact: string;
  nomContact: string;
  emailContact: string;
  adresse: string;
  ville: string;
  region: string;
  motDePasse: string;
  confirmation: string;
}
export type ErreursOrganisation = Partial<Record<keyof ValeursOrganisation, string>>;

export function validerOrganisation(v: ValeursOrganisation): ErreursOrganisation {
  const e: ErreursOrganisation = {};
  if (v.nomOrganisation.trim() === "")
    e.nomOrganisation = "Veuillez saisir le nom de l'organisation !";
  if (v.prenomContact.trim() === "") e.prenomContact = "Veuillez saisir le prénom du contact !";
  if (v.nomContact.trim() === "") e.nomContact = "Veuillez saisir le nom du contact !";
  if (v.emailContact.trim() === "") e.emailContact = "Veuillez saisir l'adresse e-mail !";
  else if (!FORMAT_EMAIL.test(v.emailContact.trim()))
    e.emailContact = "Le format de l'adresse e-mail est invalide !";
  if (v.adresse.trim() === "") e.adresse = "Veuillez saisir l'adresse de l'organisation !";
  if (v.ville.trim() === "") e.ville = "Veuillez saisir la ville !";
  if (v.region === "") e.region = "Veuillez choisir une région !";
  verifierMotDePasse(e, v.motDePasse, v.confirmation);
  return e;
}
