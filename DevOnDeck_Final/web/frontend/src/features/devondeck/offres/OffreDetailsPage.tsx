
import { useEffect, useState } from "react";
import { Link, useParams } from "@tanstack/react-router";
import Icon from "../components/Icon";
import {
  getOffreById,
  postuler,
  type OffreEmploi,
} from "../services/offreService";

function Liste({ items }: { items: string[] }) {
  return (
    <ul>
      {items.map((item, index) => (
        <li key={`${item}-${index}`}>{item}</li>
      ))}
    </ul>
  );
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
  const { id } = useParams({
    from: "/_app/developpeur/offres/$id",
  });

  const [offre, setOffre] = useState<OffreEmploi | null>(null);
  const [loading, setLoading] = useState(true);
  const [erreur, setErreur] = useState("");

  const [envoiEnCours, setEnvoiEnCours] = useState(false);
  const [candidatureEnvoyee, setCandidatureEnvoyee] = useState(false);
  const [messageCandidature, setMessageCandidature] = useState("");
  const [erreurCandidature, setErreurCandidature] = useState("");

  useEffect(() => {
    let annule = false;

    async function chargerOffre() {
      setLoading(true);
      setErreur("");

      try {
        const data = await getOffreById(Number(id));

        if (!annule) {
          setOffre(data);
        }
      } catch (error) {
        if (!annule) {
          setErreur(
            error instanceof Error
              ? error.message
              : "Impossible de charger cette offre."
          );
        }
      } finally {
        if (!annule) {
          setLoading(false);
        }
      }
    }

    void chargerOffre();

    return () => {
      annule = true;
    };
  }, [id]);

  async function handlePostuler() {
    if (!offre || envoiEnCours || candidatureEnvoyee) return;

    const confirmation = window.confirm(
      `Confirmer votre candidature à l'offre "${offre.title}" ?`
    );

    if (!confirmation) return;

    setEnvoiEnCours(true);
    setErreurCandidature("");
    setMessageCandidature("");

    try {
      await postuler(offre.id);
      setCandidatureEnvoyee(true);
      setMessageCandidature(
        "Votre candidature a été envoyée avec succès."
      );
    } catch (error) {
      setErreurCandidature(
        error instanceof Error
          ? error.message
          : "Une erreur est survenue lors de l'envoi."
      );
    } finally {
      setEnvoiEnCours(false);
    }
  }

  const retour = (
    <Link className="offre-back" to="/developpeur/offres">
      ← Retour aux offres
    </Link>
  );

  if (loading) {
    return (
      <div className="page offres-page">
        <p className="offres-message" role="status">
          Chargement de l'offre...
        </p>
      </div>
    );
  }

  if (erreur || !offre) {
    return (
      <div className="page offres-page">
        {retour}
        <p className="offres-message offres-message--erreur" role="alert">
          {erreur || "Offre introuvable."}
        </p>
      </div>
    );
  }

  return (
    <div className="page offres-page">
      {retour}

      <div className="offre-layout">
        <div className="offre-main">
          <header className="offre-header">
            <span className="offre-label">Offre d'emploi</span>

            <h1>{offre.title}</h1>
            <h3>{offre.company}</h3>

            <p>{offre.location}</p>

            <div className="offre-tags">
              <span className="offre-tag">{offre.contractType}</span>
              <span className="offre-tag">{offre.workMode}</span>
              <span className="offre-tag">{offre.experience}</span>
            </div>

            <p className="offre-date">
              Publié le : {offre.publishedDate || "Non précisée"}
            </p>
          </header>

          <section className="offre-section">
            <h2>À propos de l'entreprise</h2>
            <p>{offre.companyDescription || "Non renseigné."}</p>
          </section>

          <section className="offre-section">
            <h2>Description du poste</h2>
            <p>{offre.details || offre.description || "Non renseignée."}</p>
          </section>

          <section className="offre-section">
            <h2>Missions principales</h2>
            <Liste items={offre.missions ?? []} />
          </section>

          <section className="offre-section">
            <h2>Profil recherché</h2>
            <Liste items={offre.profile ?? []} />
          </section>

          <section className="offre-section">
            <h2>Compétences requises</h2>
            <ul className="offre-skills">
              {(offre.skills ?? []).map((skill, index) => (
                <li key={`${skill}-${index}`}>{skill}</li>
              ))}
            </ul>
          </section>

          <section className="offre-section">
            <h2>Avantages</h2>
            <Liste items={offre.advantages ?? []} />
          </section>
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

          {erreurCandidature && (
            <p className="offres-message offres-message--erreur" role="alert">
              {erreurCandidature}
            </p>
          )}

          {messageCandidature && (
            <p className="offres-message" role="status">
              {messageCandidature}
            </p>
          )}

          <button
            type="button"
            className="button button--primary"
            onClick={handlePostuler}
            disabled={envoiEnCours || candidatureEnvoyee}
          >
            {envoiEnCours
              ? "Envoi en cours..."
              : candidatureEnvoyee
                ? "Candidature envoyée"
                : "Postuler à cette offre"}
            <Icon name="briefcase" size={16} />
          </button>
        </aside>
      </div>
    </div>
  );
}
