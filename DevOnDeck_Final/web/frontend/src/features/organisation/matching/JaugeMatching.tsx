import { useId } from "react";
import { niveauMatching, pourcentageBorne } from "./matchingUtils";

interface JaugeMatchingProps {
  valeur: number;
  /** Diamètre en pixels. */
  taille?: number;
  /** Texte lu par les lecteurs d'écran, par ex. le nom du développeur. */
  etiquette?: string;
}

/** Jauge circulaire : l'arc suit le dégradé violet → corail de DevOnDeck. */
export default function JaugeMatching({ valeur, taille = 84, etiquette }: JaugeMatchingProps) {
  const idDegrade = useId();
  const pourcentage = pourcentageBorne(valeur);
  const epaisseur = Math.max(6, Math.round(taille / 11));
  const rayon = (taille - epaisseur) / 2;
  const circonference = 2 * Math.PI * rayon;
  const decalage = circonference * (1 - pourcentage / 100);

  return (
    <div
      className={`mt-jauge mt-jauge--${niveauMatching(pourcentage)}`}
      style={{ width: taille, height: taille }}
      role="img"
      aria-label={`${etiquette ? `${etiquette} : ` : ""}matching ${pourcentage} %`}
    >
      <svg width={taille} height={taille} viewBox={`0 0 ${taille} ${taille}`} aria-hidden="true">
        <defs>
          <linearGradient id={idDegrade} x1="0" y1="0" x2="1" y2="1">
            <stop offset="0%" stopColor="#5b2d8e" />
            <stop offset="100%" stopColor="#c0394f" />
          </linearGradient>
        </defs>
        <circle
          className="mt-jauge-piste"
          cx={taille / 2}
          cy={taille / 2}
          r={rayon}
          strokeWidth={epaisseur}
          fill="none"
        />
        <circle
          className="mt-jauge-arc"
          cx={taille / 2}
          cy={taille / 2}
          r={rayon}
          strokeWidth={epaisseur}
          fill="none"
          stroke={`url(#${idDegrade})`}
          strokeLinecap="round"
          strokeDasharray={circonference}
          strokeDashoffset={decalage}
          transform={`rotate(-90 ${taille / 2} ${taille / 2})`}
        />
      </svg>
      <span className="mt-jauge-valeur" style={{ fontSize: Math.round(taille / 4.2) }}>
        {pourcentage}
        <small>%</small>
      </span>
    </div>
  );
}

