
import { useEffect, useState, type FormEvent } from "react";
import { useNavigate } from "@tanstack/react-router";
import styles from "./Inscription.module.css";
import Champ, { classeErreur } from "./Champ";
import gouvernorats from "./gouvernorats";
import {
  validerDeveloppeur,
  type ErreursDeveloppeur,
  type ValeursDeveloppeur,
} from "./validation";
import { API_BASE_URL, readJson } from "../services/api";

const VIDE: ValeursDeveloppeur = {
  prenom: "",
  nom: "",
  email: "",
  adresse: "",
  ville: "",
  region: "",
  motDePasse: "",
  confirmation: "",
};

const TAILLE_MAX_PHOTO = 5 * 1024 * 1024;
const FORMATS_PHOTO = ["image/jpeg", "image/png", "image/webp"];

/** US-03 : inscription développeur avec photo de profil facultative. */
export default function InscriptionDeveloppeur() {
  const navigate = useNavigate();

  const [v, setV] = useState<ValeursDeveloppeur>(VIDE);
  const [erreurs, setErreurs] = useState<ErreursDeveloppeur>({});
  const [erreurGenerale, setErreurGenerale] = useState("");
  const [enCours, setEnCours] = useState(false);
  const [prenomInscrit, setPrenomInscrit] = useState<string | null>(null);

  // Photo sélectionnée localement avant l'envoi au serveur.
  const [photo, setPhoto] = useState<File | null>(null);
  const [erreurPhoto, setErreurPhoto] = useState("");

  // URL temporaire utilisée uniquement pour afficher l'aperçu.
  const [apercuPhoto, setApercuPhoto] = useState("");

  useEffect(() => {
    if (!photo) {
      setApercuPhoto("");
      return;
    }

    const url = URL.createObjectURL(photo);
    setApercuPhoto(url);

    return () => URL.revokeObjectURL(url);
  }, [photo]);

  function changer(champ: keyof ValeursDeveloppeur, valeur: string) {
    setV((prev) => ({ ...prev, [champ]: valeur }));

    setErreurs((prev) => {
      const suite = { ...prev };
      delete suite[champ];
      return suite;
    });
  }

  // Vérifier le format et la taille de la photo sélectionnée.
  function choisirPhoto(fichier?: File) {
    setErreurPhoto("");
    setErreurGenerale("");

    if (!fichier) return;

    if (!FORMATS_PHOTO.includes(fichier.type)) {
      setErreurPhoto("Format non accepté. Utilisez JPG, PNG ou WebP.");
      return;
    }

    if (fichier.size > TAILLE_MAX_PHOTO) {
      setErreurPhoto("La photo ne doit pas dépasser 5 Mo.");
      return;
    }

    setPhoto(fichier);
  }

  function supprimerPhoto() {
    setPhoto(null);
    setErreurPhoto("");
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

      // FormData permet d'envoyer simultanément le JSON et le fichier image.
      const donnees = new FormData();

      donnees.append(
        "donnees",
        new Blob([JSON.stringify(corps)], {
          type: "application/json",
        }),
      );

      if (photo) {
        donnees.append("photo", photo, photo.name);
      }

      const response = await fetch(
        `${API_BASE_URL}/inscription/developpeur`,
        {
          method: "POST",
          body: donnees,
          // Ne pas définir Content-Type manuellement :
          // le navigateur ajoute automatiquement la boundary multipart.
        },
      );

      if (!response.ok) {
        const data = await readJson<{
          message?: string;
          fieldErrors?: ErreursDeveloppeur;
        }>(response);

        const message =
          data?.message ?? "Inscription impossible. Veuillez réessayer.";

        if (response.status === 409) {
          setErreurs((prev) => ({ ...prev, email: message }));
        } else if (data?.fieldErrors) {
          setErreurs((prev) => ({ ...prev, ...data.fieldErrors }));
        } else {
          setErreurGenerale(message);
        }

        return;
      }

      setPrenomInscrit(v.prenom.trim());
    } catch {
      setErreurGenerale(
        `Impossible de contacter le serveur (${API_BASE_URL}).`,
      );
    } finally {
      setEnCours(false);
    }
  }

  const champ = (
    id: keyof ValeursDeveloppeur,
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
        disabled={enCours}
      />
    </Champ>
  );

  return (
    <>
      <h2>Créer mon profil développeur</h2>
      <p className={styles["intro"]}>
        Quelques informations, puis vous choisirez vos compétences.
      </p>

      <form onSubmit={handleSubmit} noValidate>
        {/* Photo de profil facultative */}
        <div
          style={{
            display: "flex",
            flexDirection: "column",
            alignItems: "center",
            gap: "12px",
            margin: "20px 0 28px",
          }}
        >
          <div
            style={{
              width: "120px",
              height: "120px",
              borderRadius: "50%",
              overflow: "hidden",
              background: "#f3edf6",
              border: "3px solid #7B2D8E",
              display: "flex",
              alignItems: "center",
              justifyContent: "center",
            }}
          >
            {apercuPhoto ? (
              <img
                src={apercuPhoto}
                alt="Aperçu de la photo de profil"
                style={{
                  width: "100%",
                  height: "100%",
                  objectFit: "cover",
                }}
              />
            ) : (
              <span style={{ fontSize: "42px", color: "#7B2D8E" }}>
                👤
              </span>
            )}
          </div>

          <label
            htmlFor="photo-profil"
            style={{
              cursor: enCours ? "not-allowed" : "pointer",
              color: "#7B2D8E",
              fontWeight: 600,
            }}
          >
            {photo ? "Changer la photo" : "Ajouter une photo de profil"}
          </label>

          <input
            id="photo-profil"
            type="file"
            accept="image/jpeg,image/png,image/webp"
            disabled={enCours}
            onChange={(event) => {
              choisirPhoto(event.target.files?.[0]);
              // Permet de sélectionner à nouveau le même fichier.
              event.target.value = "";
            }}
            style={{ maxWidth: "100%" }}
          />

          {photo && (
            <button
              type="button"
              onClick={supprimerPhoto}
              disabled={enCours}
              style={{
                border: 0,
                background: "transparent",
                color: "#c0394f",
                cursor: "pointer",
              }}
            >
              Supprimer la photo
            </button>
          )}

          <small style={{ color: "#777" }}>
            Facultative · JPG, PNG ou WebP · 5 Mo maximum
          </small>

          {erreurPhoto && (
            <p role="alert" style={{ color: "#c0394f", margin: 0 }}>
              {erreurPhoto}
            </p>
          )}
        </div>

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
              id="region"
              className={classeErreur(erreurs.region)}
              value={v.region}
              onChange={(ev) => changer("region", ev.target.value)}
              disabled={enCours}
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
          <button
            type="submit"
            className={styles["submitButton"]}
            disabled={enCours}
          >
            {enCours ? "Inscription en cours…" : "S'inscrire"}
          </button>

          <button
            type="button"
            className={styles["resetButton"]}
            disabled={enCours}
            onClick={() => {
              setV(VIDE);
              setErreurs({});
              setErreurGenerale("");
              setPhoto(null);
              setErreurPhoto("");
            }}
          >
            Réinitialiser
          </button>
        </div>
      </form>

      {prenomInscrit !== null && (
        <div className={styles["overlay"]}>
          <div className={styles["popup"]} role="dialog" aria-modal="true">
            <h3>Inscription enregistrée !</h3>
            <p>
              Bienvenue {prenomInscrit}, votre compte développeur a bien été créé.
            </p>
            <button onClick={() => void navigate({ to: "/connexion" })}>
              Se connecter
            </button>
          </div>
        </div>
      )}
    </>
  );
}
