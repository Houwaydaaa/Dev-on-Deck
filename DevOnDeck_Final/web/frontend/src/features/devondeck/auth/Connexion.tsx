
import { useState, type FormEvent } from "react";
import { Link, Navigate, useNavigate } from "@tanstack/react-router";
import styles from "./Inscription.module.css";
import PanneauMarque from "./PanneauMarque";
import Champ, { classeErreur } from "./Champ";
import { validerConnexion, type ErreursConnexion } from "./validation";
import { useAuth, type CurrentUserInput } from "../context/AuthContext";
import { API_BASE_URL, readErrorMessage, readJson } from "../services/api";
import { getHomePath } from "../utils/roles";

/**
 * Page de connexion avec un bouton Accueil en haut à gauche.
 * La mise en page et le fonctionnement du formulaire sont conservés.
 */
export default function Connexion() {
  const { user, ready, signIn } = useAuth();
  const navigate = useNavigate();

  const [email, setEmail] = useState("");
  const [motDePasse, setMotDePasse] = useState("");
  const [afficher, setAfficher] = useState(false);
  const [souvenir, setSouvenir] = useState(false);
  const [erreurs, setErreurs] = useState<ErreursConnexion>({});
  const [erreurGenerale, setErreurGenerale] = useState("");
  const [enCours, setEnCours] = useState(false);

  // Si l'utilisateur est déjà connecté, il rejoint son espace.
  if (ready && user) {
    return <Navigate to={getHomePath(user.role) as "/"} replace />;
  }

  function effacer(champ: keyof ErreursConnexion) {
    setErreurs((prev) => {
      const suite = { ...prev };
      delete suite[champ];
      return suite;
    });
    setErreurGenerale("");
  }

  async function handleSubmit(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();

    const nouvelles = validerConnexion({ email, motDePasse });
    setErreurs(nouvelles);

    if (Object.keys(nouvelles).length > 0) return;

    setEnCours(true);
    setErreurGenerale("");

    try {
      const response = await fetch(`${API_BASE_URL}/api/auth/login`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          email: email.trim(),
          password: motDePasse,
        }),
      });

      if (!response.ok) {
        setErreurGenerale(
          await readErrorMessage(
            response,
            "Connexion impossible. Veuillez réessayer.",
          ),
        );
        return;
      }

      const data = await readJson<{
        token?: string;
        user?: CurrentUserInput;
      }>(response);

      if (!data?.token || !data.user) {
        setErreurGenerale("Réponse du serveur incomplète.");
        return;
      }

      signIn(data.token, data.user, souvenir);
      await navigate({ to: getHomePath(data.user.role) as "/" });
    } catch {
      setErreurGenerale(
        `Impossible de contacter le serveur (${API_BASE_URL}).`,
      );
    } finally {
      setEnCours(false);
    }
  }

  return (
    <div className={styles["page"]}>
      {/* Bouton Accueil : retour vers la page d'accueil publique */}
      <Link
        to="/"
        aria-label="Retour à l'accueil"
        title="Accueil"
        style={{
          position: "absolute",
          top: "20px",
          left: "20px",
          zIndex: 10,
          width: "44px",
          height: "44px",
          display: "flex",
          alignItems: "center",
          justifyContent: "center",
          borderRadius: "12px",
          backgroundColor: "#f7f0f9",
          border: "1px solid #eadced",
          color: "#7b2d8e",
          textDecoration: "none",
          fontSize: "23px",
          transition: "all 0.2s ease",
        }}
      >
        <span aria-hidden="true">⌂</span>
      </Link>

      <PanneauMarque
        slogan={["Heureux de vous revoir.", "Reprenez votre projet."]}
        description="Retrouvez votre espace : profils, offres et candidatures vous attendent."
      />

      <section className={styles["container"]}>
        <div className={styles["contenu"]}>
          <h2>Connexion</h2>

          <p className={styles["intro"]}>
            Entrez vos informations pour accéder à votre compte.
          </p>

          <form onSubmit={handleSubmit} noValidate>
            <Champ id="email" label="Adresse email" erreur={erreurs.email}>
              <input
                id="email"
                type="email"
                autoComplete="email"
                placeholder="vous@exemple.com"
                className={classeErreur(erreurs.email)}
                value={email}
                onChange={(ev) => {
                  setEmail(ev.target.value);
                  effacer("email");
                }}
              />
            </Champ>

            <Champ
              id="motDePasse"
              label="Mot de passe"
              erreur={erreurs.motDePasse}
            >
              <div className={styles["champMotDePasse"]}>
                <input
                  id="motDePasse"
                  type={afficher ? "text" : "password"}
                  autoComplete="current-password"
                  placeholder="Votre mot de passe"
                  className={classeErreur(erreurs.motDePasse)}
                  value={motDePasse}
                  onChange={(ev) => {
                    setMotDePasse(ev.target.value);
                    effacer("motDePasse");
                  }}
                />

                <button
                  type="button"
                  className={styles["afficher"]}
                  onClick={() => setAfficher(!afficher)}
                >
                  {afficher ? "Masquer" : "Afficher"}
                </button>
              </div>
            </Champ>

            <label className={styles["souvenir"]}>
              <input
                type="checkbox"
                checked={souvenir}
                onChange={(ev) => setSouvenir(ev.target.checked)}
              />
              Se souvenir de moi
            </label>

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
                {enCours ? "Connexion en cours…" : "Se connecter"}
              </button>
            </div>
          </form>

          <p className={styles["lien"]}>
            Pas encore de compte ?{" "}
            <Link to="/inscription">Créer un compte</Link>
          </p>
        </div>
      </section>
    </div>
  );
}
