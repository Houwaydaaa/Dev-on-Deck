import { useState, type FormEvent } from "react";
import { useNavigate } from "@tanstack/react-router";
import styles from "./Inscription.module.css";
import Champ, { classeErreur } from "./Champ";
import gouvernorats from "./gouvernorats";
import { validerDeveloppeur, type ErreursDeveloppeur, type ValeursDeveloppeur } from "./validation";
import { API_BASE_URL, readJson } from "../services/api";

const VIDE: ValeursDeveloppeur = {
  prenom: "", nom: "", email: "", adresse: "", ville: "", region: "", motDePasse: "", confirmation: "",
};

/** US-03 : inscription développeur (POST /inscription/developpeur). */
export default function InscriptionDeveloppeur() {
  const navigate = useNavigate();
  const [v, setV] = useState<ValeursDeveloppeur>(VIDE);
  const [erreurs, setErreurs] = useState<ErreursDeveloppeur>({});
  const [erreurGenerale, setErreurGenerale] = useState("");
  const [enCours, setEnCours] = useState(false);
  const [prenomInscrit, setPrenomInscrit] = useState<string | null>(null);

  function changer(champ: keyof ValeursDeveloppeur, valeur: string) {
    setV((prev) => ({ ...prev, [champ]: valeur }));
    setErreurs((prev) => { const suite = { ...prev }; delete suite[champ]; return suite; });
  }

  async function handleSubmit(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const nouvelles = validerDeveloppeur(v);
    setErreurs(nouvelles);
    if (Object.keys(nouvelles).length > 0) return;

    setEnCours(true);
    setErreurGenerale("");
    try {
      const { confirmation: _confirmation, ...corps } = v;
      const response = await fetch(`${API_BASE_URL}/inscription/developpeur`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(corps),
      });
      if (!response.ok) {
        const data = await readJson<{ message?: string; fieldErrors?: ErreursDeveloppeur }>(response);
        const message = data?.message ?? "Inscription impossible. Veuillez réessayer.";
        if (response.status === 409) setErreurs((prev) => ({ ...prev, email: message }));
        else if (data?.fieldErrors) setErreurs((prev) => ({ ...prev, ...data.fieldErrors }));
        else setErreurGenerale(message);
        return;
      }
      setPrenomInscrit(v.prenom.trim());
    } catch {
      setErreurGenerale(`Impossible de contacter le serveur (${API_BASE_URL}).`);
    } finally {
      setEnCours(false);
    }
  }

  const champ = (id: keyof ValeursDeveloppeur, label: string, placeholder: string, type = "text", auto = "off") => (
    <Champ id={id} label={label} erreur={erreurs[id]}>
      <input
        id={id} type={type} autoComplete={auto} placeholder={placeholder}
        className={classeErreur(erreurs[id])} value={v[id]}
        onChange={(ev) => changer(id, ev.target.value)}
      />
    </Champ>
  );

  return (
    <>
      <h2>Créer mon profil développeur</h2>
      <p className={styles["intro"]}>Quelques informations, puis vous choisirez vos compétences.</p>

      <form onSubmit={handleSubmit} noValidate>
        <div className={styles["row"]}>
          {champ("prenom", "Prénom", "Votre prénom", "text", "given-name")}
          {champ("nom", "Nom", "Votre nom", "text", "family-name")}
        </div>
        {champ("email", "Adresse email", "vous@exemple.com", "email", "email")}
        {champ("adresse", "Adresse", "Rue, numéro", "text", "street-address")}
        <div className={styles["row"]}>
          {champ("ville", "Ville", "Tunis")}
          <Champ id="region" label="État / Région" erreur={erreurs.region}>
            <select
              id="region" className={classeErreur(erreurs.region)} value={v.region}
              onChange={(ev) => changer("region", ev.target.value)}
            >
              <option value="">-- Choisir --</option>
              {gouvernorats.map((g) => <option key={g} value={g}>{g}</option>)}
            </select>
          </Champ>
        </div>
        <div className={styles["row"]}>
          {champ("motDePasse", "Mot de passe", "8 caractères, majuscule, minuscule, chiffre", "password", "new-password")}
          {champ("confirmation", "Confirmer le mot de passe", "Répétez le mot de passe", "password", "new-password")}
        </div>

        {erreurGenerale && <p className={styles["alerte"]} role="alert">{erreurGenerale}</p>}

        <div className={styles["buttons"]}>
          <button type="submit" className={styles["submitButton"]} disabled={enCours}>
            {enCours ? "Inscription en cours…" : "S'inscrire"}
          </button>
          <button
            type="button" className={styles["resetButton"]}
            onClick={() => { setV(VIDE); setErreurs({}); setErreurGenerale(""); }}
          >
            Réinitialiser
          </button>
        </div>
      </form>

      {prenomInscrit !== null && (
        <div className={styles["overlay"]}>
          <div className={styles["popup"]} role="dialog" aria-modal="true">
            <h3>Inscription enregistrée !</h3>
            <p>Bienvenue {prenomInscrit}, votre compte développeur a bien été créé.</p>
            <button onClick={() => void navigate({ to: "/connexion" })}>Se connecter</button>
          </div>
        </div>
      )}
    </>
  );
}
