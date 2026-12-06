import type { CSSProperties } from "react";
import { Link } from "@tanstack/react-router";
import Icon from "../components/Icon";

const PROFILE_STEPS = [
  { label: "Informations personnelles", complete: true },
  { label: "Titre professionnel", complete: true },
  { label: "Localisation", complete: true },
  { label: "Compétences techniques", complete: false },
  { label: "Expériences professionnelles", complete: false },
];

const EXAMPLE_OFFERS = [
  { title: "Développeuse front-end React", company: "Studio Digital", initials: "SD", city: "Tunis", match: 92 },
  { title: "Développeur full-stack TypeScript", company: "Atlas Tech", initials: "AT", city: "Ariana", match: 87 },
  { title: "Développeuse web junior", company: "Nova Conseil", initials: "NC", city: "Télétravail", match: 81 },
];

const EXAMPLE_APPLICATIONS = [
  { title: "Développeuse front-end", company: "Studio Digital", status: "Entretien planifié", review: false },
  { title: "Développeuse React", company: "Atlas Tech", status: "Profil en cours d’étude", review: true },
  { title: "Intégratrice web", company: "Nova Conseil", status: "Candidature envoyée", review: true },
];

function reveal(order: number): CSSProperties {
  return { "--order": order } as CSSProperties;
}

/** Tableau de bord développeur : contenu de démonstration explicitement identifié. */
export default function EspaceDeveloppeur() {
  return (
    <div className="page developer-dashboard">
      <header className="developer-editorial reveal-block" style={reveal(0)}>
        <span className="code-motif" aria-hidden="true">&lt;/&gt;</span>
        <div className="developer-editorial-copy">
          <p className="eyebrow">Espace développeur</p>
          <h1>Votre parcours commence ici</h1>
          <p>Complétez votre profil professionnel, explorez les offres et gardez une vue claire sur vos candidatures.</p>
        </div>
        <Link className="button button--primary" to="/developpeur/profil/creation">
          Compléter mon profil <Icon name="arrow" size={18} />
        </Link>
      </header>

      <div className="developer-grid">
        <div className="developer-main">
          <section className="dashboard-panel reveal-block" style={reveal(1)} aria-labelledby="profil-progression-titre">
            <div className="dashboard-panel-header">
              <div>
                <h2 id="profil-progression-titre">Finalisez votre profil</h2>
                <p>Quelques informations renforcent la confiance des organisations.</p>
              </div>
              <span className="example-tag">Exemple de progression</span>
            </div>
            <div className="progress-summary"><strong>3 étapes sur 5</strong><span>60 % complété</span></div>
            <div className="profile-progress-track" role="progressbar" aria-label="Exemple de complétion du profil" aria-valuemin={0} aria-valuemax={100} aria-valuenow={60}>
              <div className="profile-progress-value" />
            </div>
            <ul className="profile-checklist">
              {PROFILE_STEPS.map((step) => (
                <li key={step.label} className={step.complete ? "is-complete" : ""}>
                  <span className="check-step" aria-hidden="true">{step.complete ? <Icon name="check" size={15} /> : null}</span>
                  {step.label}
                </li>
              ))}
            </ul>
            <Link className="panel-link" to="/developpeur/profil/creation">Mettre à jour mon profil <Icon name="arrow" size={16} /></Link>
          </section>

          <section className="dashboard-panel reveal-block" style={reveal(2)} aria-labelledby="offres-recentes-titre">
            <div className="dashboard-panel-header">
              <div>
                <h2 id="offres-recentes-titre">Offres récentes</h2>
                <p>Une sélection adaptée à un profil front-end.</p>
              </div>
              <span className="example-tag">Exemples fictifs</span>
            </div>
            <ul className="offer-list">
              {EXAMPLE_OFFERS.map((offer) => (
                <li key={offer.title}>
                  <Link className="offer-row" to="/developpeur/offres" aria-label={`${offer.title}, ${offer.company}, exemple de matching ${offer.match} %`}>
                    <span className="offer-company-mark" aria-hidden="true">{offer.initials}</span>
                    <div className="offer-copy">
                      <h3>{offer.title}</h3>
                      <p><span>{offer.company}</span><span><Icon name="location" size={14} />{offer.city}</span></p>
                    </div>
                    <span className="match-badge">{offer.match} % matching</span>
                  </Link>
                </li>
              ))}
            </ul>
            <Link className="panel-link" to="/developpeur/offres">Voir toutes les offres <Icon name="arrow" size={16} /></Link>
          </section>
        </div>

        <aside className="developer-aside" aria-label="Suivi des candidatures">
          <section className="dashboard-panel reveal-block" style={reveal(3)} aria-labelledby="candidatures-titre">
            <div className="dashboard-panel-header">
              <div>
                <h2 id="candidatures-titre">Mes candidatures</h2>
                <p>Votre suivi en un coup d’œil.</p>
              </div>
              <span className="example-tag">Exemples fictifs</span>
            </div>
            <div className="application-total"><strong>3</strong><span>candidatures actives</span></div>
            <ul className="application-list">
              {EXAMPLE_APPLICATIONS.map((application) => (
                <li key={application.title} className="application-row">
                  <h3>{application.title}</h3>
                  <p>{application.company}</p>
                  <span className={`status-badge${application.review ? " status-badge--review" : ""}`}>{application.status}</span>
                </li>
              ))}
            </ul>
            <Link className="panel-link" to="/developpeur/candidatures">Suivre mes candidatures <Icon name="arrow" size={16} /></Link>
          </section>
        </aside>
      </div>
    </div>
  );
}
