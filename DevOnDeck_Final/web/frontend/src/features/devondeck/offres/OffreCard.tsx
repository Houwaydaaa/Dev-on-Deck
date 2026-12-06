import { Link } from "@tanstack/react-router";
import Icon from "../components/Icon";
import type { Offre } from "./types";

export default function OffreCard({ offre }: { offre: Offre }) {
  return (
    <article className="offre-card">
      <div className="offre-card__head">
        <div>
          <h3>{offre.title}</h3>
          <p className="offre-card__company">{offre.company}</p>
        </div>
        <span className="offre-tag">{offre.contractType}</span>
      </div>
      <p className="offre-card__meta">{offre.location}{offre.workMode ? ` · ${offre.workMode}` : ""}</p>
      <p className="offre-card__description">{offre.description}</p>
      <ul className="offre-skills" aria-label="Compétences">
        {offre.skills.map((skill) => <li key={skill}>{skill}</li>)}
      </ul>
      <Link className="button button--primary" to="/developpeur/offres/$id" params={{ id: String(offre.id) }}>
        Voir les détails <Icon name="arrow" size={16} />
      </Link>
    </article>
  );
}
