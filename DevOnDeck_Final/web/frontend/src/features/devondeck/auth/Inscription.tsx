
import { useState } from "react";
import { Link } from "@tanstack/react-router";
import styles from "./Inscription.module.css";
import PanneauMarque from "./PanneauMarque";
import InscriptionDeveloppeur from "./InscriptionDeveloppeur";
import InscriptionOrganisation from "./InscriptionOrganisation";

type Onglet = "developpeur" | "organisation";

/** Page d'inscription : onglets Développeur / Organisation. */
export default function Inscription() {
  const [onglet, setOnglet] = useState<Onglet>("developpeur");

  return (
    <div className={styles["page"]}>
      {/* Icône pour retourner à la page d'accueil */}
      <Link
        to="/"
        aria-label="Retour à l'accueil"
        title="Accueil"
        style={{
          position: "fixed",
          top: "24px",
          left: "24px",
          zIndex: 100,
          width: "42px",
          height: "42px",
          display: "flex",
          alignItems: "center",
          justifyContent: "center",
          borderRadius: "12px",
          background: "#ffffff",
          color: "#7B2D8E",
          boxShadow: "0 2px 10px rgba(0,0,0,0.10)",
          textDecoration: "none",
        }}
      >
        <svg
          viewBox="0 0 24 24"
          width="22"
          height="22"
          fill="none"
          stroke="currentColor"
          strokeWidth="2"
          strokeLinecap="round"
          strokeLinejoin="round"
          aria-hidden="true"
        >
          <path d="m3 10 9-7 9 7" />
          <path d="M5 9v12h14V9" />
          <path d="M9 21v-7h6v7" />
        </svg>
      </Link>

      <PanneauMarque />

      <section className={styles["container"]}>
        <div className={styles["contenu"]}>
          <div className={styles["onglets"]} role="tablist">
            {(["developpeur", "organisation"] as const).map((o) => (
              <button
                key={o}
                type="button"
                role="tab"
                aria-selected={onglet === o}
                className={`${styles["onglet"]} ${onglet === o ? styles["actif"] : ""}`}
                onClick={() => setOnglet(o)}
              >
                {o === "developpeur" ? "Développeur" : "Organisation"}
              </button>
            ))}
          </div>

          {onglet === "developpeur" ? (
            <InscriptionDeveloppeur />
          ) : (
            <InscriptionOrganisation />
          )}

          <p className={styles["lien"]}>
            Déjà inscrit ? <Link to="/connexion">Se connecter</Link>
          </p>
        </div>
      </section>
    </div>
  );
}
 