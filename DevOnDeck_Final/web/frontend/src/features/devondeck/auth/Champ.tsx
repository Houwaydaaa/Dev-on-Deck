import type { ReactNode } from "react";
import styles from "./Inscription.module.css";

/** Un champ du formulaire : label, contrôle et message d'erreur (même modèle que Projet_DevOnDeck). */
export default function Champ({
  id,
  label,
  erreur,
  children,
}: {
  id: string;
  label: string;
  erreur?: string | undefined;
  children: ReactNode;
}) {
  return (
    <div className={styles["formGroup"]}>
      <label htmlFor={id}>{label}</label>
      {children}
      {erreur && (
        <span id={`${id}-erreur`} className={styles["errorMessage"]} role="alert">
          {erreur}
        </span>
      )}
    </div>
  );
}

export const classeErreur = (erreur?: string) => (erreur ? styles["inputError"] : "");
