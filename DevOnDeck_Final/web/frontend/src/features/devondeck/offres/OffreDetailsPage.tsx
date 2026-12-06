import { useEffect, useState } from "react";
import { Link, useParams } from "@tanstack/react-router";
import Icon from "../components/Icon";
import { getOffre } from "./offreService";
import type { Offre } from "./types";

function Liste({ items }: { items: string[] }) {
  return <ul>{items.map((item) => <li key={item}>{item}</li>)}</ul>;
}

function Info({ label, value }: { label: string; value: string }) {
  return (
    <div className="offre-info">
      <span>{label}</span>
      <strong>{value || "—"}</strong>
    </div>
  );
}

/** Détail d'une offre (/developpeur/offres/$id). */
export default function OffreDetailsPage() {
  const { id } = useParams({ from: "/_app/developpeur/offres/$id" });
  const [offre, setOffre] = useState<Offre | null>(null);
  const [loading, setLoading] = useState(true);
  const [erreur, setErreur] = useState("");

  useEffect(() => {
    let annule = false;
    setLoading(true);
    setErreur("");
    getOffre(id)
      .then((data) => { if (!annule) setOffre(data); })
      .catch((e) => { if (!annule) setErreur(e instanceof Error ? e.message : "Impossible de charger cette offre."); })
      .finally(() => { if (!annule) setLoading(false); });
    return () => { annule = true; };
  }, [id]);

  const retour = (
    <Link className="offre-back" to="/developpeur/offres">← Retour aux offres</Link>
  );

  if (loading) return <div className="page offres-page"><p className="offres-message" role="status">Chargement de l’offre...</p></div>;

  if (erreur || !offre) {
    return (
      <div className="page offres-page">
        {retour}
        <p className="offres-message offres-message--erreur" role="alert">{erreur || "Offre introuvable."}</p>
      </div>
    );
  }

  return (
    <div className="page offres-page">
      {retour}
      <div className="offre-layout">
        <div className="offre-main">
          <header className="offre-header">
            <span className="offre-label">Offre d’emploi</span>
            <h1>{offre.title}</h1>
            <h3>{offre.company}</h3>
            <p>{offre.location}</p>
            <div className="offre-tags">
              <span className="offre-tag">{offre.contractType}</span>
              <span className="offre-tag">{offre.workMode}</span>
              <span className="offre-tag">{offre.experience}</span>
            </div>
            <p className="offre-date">Publié le : {offre.publishedDate}</p>
          </header>

          <section className="offre-section"><h2>À propos de l’entreprise</h2><p>{offre.companyDescription}</p></section>
          <section className="offre-section"><h2>Description du poste</h2><p>{offre.details || offre.description}</p></section>
          <section className="offre-section"><h2>Missions principales</h2><Liste items={offre.missions} /></section>
          <section className="offre-section"><h2>Profil recherché</h2><Liste items={offre.profile} /></section>
          <section className="offre-section">
            <h2>Compétences requises</h2>
            <ul className="offre-skills">{offre.skills.map((s) => <li key={s}>{s}</li>)}</ul>
          </section>
          <section className="offre-section"><h2>Avantages</h2><Liste items={offre.advantages} /></section>
        </div>

        <aside className="offre-sidebar">
          <h2>Informations sur le poste</h2>
          <Info label="Type de contrat" value={offre.contractType} />
          <Info label="Localisation" value={offre.location} />
          <Info label="Mode de travail" value={offre.workMode} />
          <Info label="Expérience" value={offre.experience} />
          <Info label="Durée" value={offre.duration} />
          <Info label="Salaire" value={offre.salary} />
          <Info label="Date limite" value={offre.deadline} />
          {/* La candidature n'existe pas encore (rubrique « Mes candidatures » à venir). */}
          <button type="button" className="button button--primary" disabled title="Bientôt disponible">
            Postuler à cette offre <Icon name="briefcase" size={16} />
          </button>
        </aside>
      </div>
    </div>
  );
}
