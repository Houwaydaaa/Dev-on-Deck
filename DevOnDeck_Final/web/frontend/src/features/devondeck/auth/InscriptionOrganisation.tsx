import { useState, type FormEvent } from "react";
import { useNavigate } from "@tanstack/react-router";
import styles from "./Inscription.module.css";
import Champ, { classeErreur } from "./Champ";
import gouvernorats from "./gouvernorats";
import {
  validerOrganisation,
  type ErreursOrganisation,
  type ValeursOrganisation,
} from "./validation";
import { API_BASE_URL, readJson } from "../services/api";

const VIDE: ValeursOrganisation = {
  nomOrganisation: "",
  prenomContact: "",
  nomContact: "",
  emailContact: "",
  adresse: "",
  ville: "",
  region: "",
  motDePasse: "",
  confirmation: "",
};

/** US-04 : inscription organisation (POST /inscription/organisation). */
export default function InscriptionOrganisation() {
  const navigate = useNavigate();
  const [v, setV] = useState<ValeursOrganisation>(VIDE);
  const [erreurs, setErreurs] = useState<ErreursOrganisation>({});
  const [erreurGenerale, setErreurGenerale] = useState("");
  const [enCours, setEnCours] = useState(false);
  const [inscrit, setInscrit] = useState<{ prenom: string; organisation: string } | null>(null);

  function changer(champ: keyof ValeursOrganisation, valeur: string) {
    setV((prev) => ({ ...prev, [champ]: valeur }));
    setErreurs((prev) => {
      const suite = { ...prev };
      delete suite[champ];
      return suite;
    });
  }

  async function handleSubmit(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const nouvelles = validerOrganisation(v);
    setErreurs(nouvelles);
    if (Object.keys(nouvelles).length > 0) return;

    setEnCours(true);
    setErreurGenerale("");
    try {
      const { confirmation: _confirmation, ...corps } = v;
      const response = await fetch(`${API_BASE_URL}/inscription/organisation`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(corps),
      });
      if (!response.ok) {
        const data = await readJson<{ message?: string; fieldErrors?: ErreursOrganisation }>(
          response,
        );
        const message = data?.message ?? "Inscription impossible. Veuillez réessayer.";
        if (response.status === 409) setErreurs((prev) => ({ ...prev, emailContact: message }));
        else if (data?.fieldErrors) setErreurs((prev) => ({ ...prev, ...data.fieldErrors }));
        else setErreurGenerale(message);
        return;
      }
      setInscrit({ prenom: v.prenomContact.trim(), organisation: v.nomOrganisation.trim() });
    } catch {
      setErreurGenerale(`Impossible de contacter le serveur (${API_BASE_URL}).`);
    } finally {
      setEnCours(false);
    }
  }

  const champ = (
    id: keyof ValeursOrganisation,
    label: string,
    placeholder: string,
    type = "text",
    auto = "off",
  ) => (
    <Champ id={id} label={label} erreur={erreurs[id]}>
      <input
        id={id}
        type={type}
        autoComplete={auto}
        placeholder={placeholder}
        className={classeErreur(erreurs[id])}
        value={v[id]}
        onChange={(ev) => changer(id, ev.target.value)}
      />
    </Champ>
  );

  return (
    <>
      <h2>Créer le compte de mon organisation</h2>
      <p className={styles["intro"]}>Quelques informations, puis vous publierez vos postes.</p>

      <form onSubmit={handleSubmit} noValidate>
        {champ(
          "nomOrganisation",
          "Nom de l'organisation",
          "Entreprise, startup ou association",
          "text",
          "organization",
        )}
        <div className={styles["row"]}>
          {champ("prenomContact", "Prénom du contact", "Prénom", "text", "given-name")}
          {champ("nomContact", "Nom du contact", "Nom", "text", "family-name")}
        </div>
        {champ("emailContact", "E-mail de contact", "contact@organisation.com", "email", "email")}
        {champ("adresse", "Adresse de l'organisation", "Rue, numéro", "text", "street-address")}
        <div className={styles["row"]}>
          {champ("ville", "Ville", "Tunis")}
          <Champ id="region" label="État / Région" erreur={erreurs.region}>
            <select
              id="region"
              className={classeErreur(erreurs.region)}
              value={v.region}
              onChange={(ev) => changer("region", ev.target.value)}
            >
              <option value="">-- Choisir --</option>
              {gouvernorats.map((g) => (
                <option key={g} value={g}>
                  {g}
                </option>
              ))}
            </select>
          </Champ>
        </div>
        <div className={styles["row"]}>
          {champ(
            "motDePasse",
            "Mot de passe",
            "8 caractères, majuscule, minuscule, chiffre",
            "password",
            "new-password",
          )}
          {champ(
            "confirmation",
            "Confirmer le mot de passe",
            "Répétez le mot de passe",
            "password",
            "new-password",
          )}
        </div>

        {erreurGenerale && (
          <p className={styles["alerte"]} role="alert">
            {erreurGenerale}
          </p>
        )}

        <div className={styles["buttons"]}>
          <button type="submit" className={styles["submitButton"]} disabled={enCours}>
            {enCours ? "Inscription en cours…" : "S'inscrire"}
          </button>
          <button
            type="button"
            className={styles["resetButton"]}
            onClick={() => {
              setV(VIDE);
              setErreurs({});
              setErreurGenerale("");
            }}
          >
            Réinitialiser
          </button>
        </div>
      </form>

      {inscrit && (
        <div className={styles["overlay"]}>
          <div className={styles["popup"]} role="dialog" aria-modal="true">
            <h3>Inscription enregistrée !</h3>
            <p>
              Merci {inscrit.prenom}, le compte de {inscrit.organisation} a bien été créé.
            </p>
            <button onClick={() => void navigate({ to: "/connexion" })}>Se connecter</button>
          </div>
        </div>
      )}
    </>
  );
}
