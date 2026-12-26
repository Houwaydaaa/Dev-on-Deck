import { Link } from "@tanstack/react-router";
import Icon from "../components/Icon";
import { useAuth } from "../context/AuthContext";
import type { Offre } from "./types";

interface Props {
  offre: Offre;
  publicMode?: boolean;
}

export default function OffreCard({ offre, publicMode = false }: Props) {
  // Récupérer l'utilisateur connecté.
  const { user } = useAuth();

  // Vérifier si une session est active.
  const estConnecte = user !== null;

  return (
    <article className="offre-card">
      <div className="offre-card__head">
        <div>
          <h3>{offre.title}</h3>
          <p className="offre-card__company">{offre.company}</p>
        </div>

        <span className="offre-tag">{offre.contractType}</span>
      </div>

      <p className="offre-card__meta">
        {offre.location}
        {offre.workMode ? ` · ${offre.workMode}` : ""}
      </p>

      <p className="offre-card__description">{offre.description}</p>

      <ul className="offre-skills" aria-label="Compétences">
        {(Array.isArray(offre.skills) ? offre.skills : []).map((skill) => (
          <li key={skill}>{skill}</li>
        ))}
      </ul>

      {publicMode ? (
        estConnecte ? (
          <Link
            className="button button--primary"
            to="/offres/$id"
            params={{ id: String(offre.id) }}
          >
            Voir les détails <Icon name="arrow" size={16} />
          </Link>
        ) : (
          <Link className="button button--primary" to="/connexion">
            Voir les détails <Icon name="arrow" size={16} />
          </Link>
        )
      ) : (
        <Link
          className="button button--primary"
          to="/developpeur/offres/$id"
          params={{ id: String(offre.id) }}
        >
          Voir les détails <Icon name="arrow" size={16} />
        </Link>
      )}
    </article>
  );
}
