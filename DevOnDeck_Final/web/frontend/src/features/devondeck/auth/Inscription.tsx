import { useState } from "react";
import { Link } from "@tanstack/react-router";
import styles from "./Inscription.module.css";
import PanneauMarque from "./PanneauMarque";
import InscriptionDeveloppeur from "./InscriptionDeveloppeur";
import InscriptionOrganisation from "./InscriptionOrganisation";

type Onglet = "developpeur" | "organisation";

/** Page d'inscription : onglets Développeur / Organisation (comme App.jsx de Projet_DevOnDeck). */
export default function Inscription() {
  const [onglet, setOnglet] = useState<Onglet>("developpeur");
  return (
    <div className={styles["page"]}>
      <PanneauMarque />
      <section className={styles["container"]}>
        <div className={styles["contenu"]}>
          <div className={styles["onglets"]} role="tablist">
            {(["developpeur", "organisation"] as const).map((o) => (
              <button
                key={o} type="button" role="tab" aria-selected={onglet === o}
                className={`${styles["onglet"]} ${onglet === o ? styles["actif"] : ""}`}
                onClick={() => setOnglet(o)}
              >
                {o === "developpeur" ? "Développeur" : "Organisation"}
              </button>
            ))}
          </div>

          {onglet === "developpeur" ? <InscriptionDeveloppeur /> : <InscriptionOrganisation />}

          <p className={styles["lien"]}>
            Déjà inscrit ? <Link to="/connexion">Se connecter</Link>
          </p>
        </div>
      </section>
    </div>
  );
}
