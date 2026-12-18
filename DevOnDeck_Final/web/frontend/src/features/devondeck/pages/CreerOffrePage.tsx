
import { useState, type FormEvent } from "react";
import { creerOffre } from "../services/offreService";
import "../styles/offres.pages.css";

const formulaireInitial = {
  title: "",
  location: "",
  description: "",
  companyDescription: "",
  contractType: "",
  workMode: "",
  experience: "",
  duration: "",
  salary: "",
  deadline: "",
  details: "",
  missions: "",
  profile: "",
  skills: "",
  advantages: "",
};

export default function CreerOffrePage() {
  const [form, setForm] = useState(formulaireInitial);
  const [loading, setLoading] = useState(false);
  const [erreur, setErreur] = useState("");
  const [succes, setSucces] = useState("");

  function modifierChamp(
    champ: keyof typeof formulaireInitial,
    valeur: string
  ) {
    setForm((ancien) => ({
      ...ancien,
      [champ]: valeur,
    }));
  }

  async function envoyer(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setErreur("");
    setSucces("");
    setLoading(true);

    try {
      await creerOffre({
        title: form.title.trim(),
        location: form.location.trim(),
        description: form.description.trim(),
        companyDescription: form.companyDescription.trim(),
        contractType: form.contractType,
        workMode: form.workMode,
        experience: form.experience,
        duration: form.duration.trim(),
        salary: form.salary.trim(),
        deadline: form.deadline || "",
        details: form.details.trim(),
        missions: form.missions
          .split("\n")
          .map((v) => v.trim())
          .filter(Boolean),
        profile: form.profile
          .split("\n")
          .map((v) => v.trim())
          .filter(Boolean),
        skills: form.skills
          .split(",")
          .map((v) => v.trim())
          .filter(Boolean),
        advantages: form.advantages
          .split("\n")
          .map((v) => v.trim())
          .filter(Boolean),
      });

      setSucces("Votre offre a été publiée avec succès !");
      setForm(formulaireInitial);
    } catch (error) {
      setErreur(
        error instanceof Error
          ? error.message
          : "Impossible de publier votre offre."
      );
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="page offres-page">

      {/* EN-TÊTE */}
      <div className="page-heading">
        <span className="eyebrow">ESPACE ORGANISATION</span>
        <h1>Publier une nouvelle offre</h1>
        <p>
          Complétez les informations ci-dessous pour présenter
          votre opportunité aux développeurs de DevOnDeck.
        </p>
      </div>

      <form className="offre-main" onSubmit={envoyer}>

        {/* 1. INFORMATIONS GÉNÉRALES */}
        <section className="offre-section">
          <h2>1. Informations générales</h2>
          <p>Présentez le poste et les conditions proposées.</p>

          <p>
            <label htmlFor="titre">Titre du poste *</label>
            <input
              id="titre"
              className="offre-form-input"
              type="text"
              required
              value={form.title}
              onChange={(e) => modifierChamp("title", e.target.value)}
              placeholder="Ex : Développeur Full Stack"
            />
          </p>

          <p>
            <label htmlFor="lieu">Lieu de travail *</label>
            <input
              id="lieu"
              className="offre-form-input"
              type="text"
              required
              value={form.location}
              onChange={(e) => modifierChamp("location", e.target.value)}
              placeholder="Ex : Bizerte, Tunis..."
            />
          </p>

          <p>
            <label htmlFor="contrat">Type de contrat *</label>
            <select
              id="contrat"
              className="offre-form-input"
              required
              value={form.contractType}
              onChange={(e) => modifierChamp("contractType", e.target.value)}
            >
              <option value="">Choisir un contrat</option>
              <option value="CDI">CDI</option>
              <option value="CDD">CDD</option>
              <option value="Stage">Stage</option>
              <option value="Freelance">Freelance</option>
              <option value="Alternance">Alternance</option>
            </select>
          </p>

          <p>
            <label htmlFor="mode">Mode de travail</label>
            <select
              id="mode"
              className="offre-form-input"
              value={form.workMode}
              onChange={(e) => modifierChamp("workMode", e.target.value)}
            >
              <option value="">Choisir un mode</option>
              <option value="Présentiel">Présentiel</option>
              <option value="Distanciel">Distanciel</option>
              <option value="Hybride">Hybride</option>
            </select>
          </p>

          <p>
            <label htmlFor="experience">Expérience demandée</label>
            <input
              id="experience"
              className="offre-form-input"
              type="text"
              value={form.experience}
              onChange={(e) => modifierChamp("experience", e.target.value)}
              placeholder="Ex : Débutant, 2 ans..."
            />
          </p>

          <p>
            <label htmlFor="duree">Durée</label>
            <input
              id="duree"
              className="offre-form-input"
              type="text"
              value={form.duration}
              onChange={(e) => modifierChamp("duration", e.target.value)}
              placeholder="Ex : 6 mois"
            />
          </p>

          <p>
            <label htmlFor="salaire">Salaire</label>
            <input
              id="salaire"
              className="offre-form-input"
              type="text"
              value={form.salary}
              onChange={(e) => modifierChamp("salary", e.target.value)}
              placeholder="Ex : Selon le profil"
            />
          </p>

          <p>
            <label htmlFor="dateLimite">Date limite de candidature</label>
            <input
              id="dateLimite"
              className="offre-form-input"
              type="date"
              min={new Date().toISOString().split("T")[0]}
              value={form.deadline}
              onChange={(e) => modifierChamp("deadline", e.target.value)}
            />
          </p>
        </section>

        {/* 2. DESCRIPTION DE L'OFFRE */}
        <section className="offre-section">
          <h2>2. Description de l'offre</h2>
          <p>Donnez aux développeurs une vision claire de l'opportunité.</p>

          <p>
            <label htmlFor="description">Description courte *</label>
            <textarea
              id="description"
              className="offre-form-input"
              required
              rows={3}
              value={form.description}
              onChange={(e) => modifierChamp("description", e.target.value)}
              placeholder="Présentez brièvement le poste et son objectif..."
            />
          </p>

          <p>
            <label htmlFor="entreprise">Présentation de l'entreprise</label>
            <textarea
              id="entreprise"
              className="offre-form-input"
              rows={4}
              value={form.companyDescription}
              onChange={(e) =>
                modifierChamp("companyDescription", e.target.value)
              }
              placeholder="Présentez votre entreprise et son activité..."
            />
          </p>

          <p>
            <label htmlFor="details">Description détaillée</label>
            <textarea
              id="details"
              className="offre-form-input"
              rows={5}
              value={form.details}
              onChange={(e) => modifierChamp("details", e.target.value)}
              placeholder="Ajoutez les détails et informations complémentaires du poste..."
            />
          </p>
        </section>

        {/* 3. MISSIONS */}
        <section className="offre-section">
          <h2>3. Missions et responsabilités</h2>
          <p>
            Décrivez les principales responsabilités du futur collaborateur.
          </p>

          <p>
            <label htmlFor="missions">Missions principales</label>
            <textarea
              id="missions"
              className="offre-form-input"
              rows={5}
              value={form.missions}
              onChange={(e) => modifierChamp("missions", e.target.value)}
              placeholder={"Une mission par ligne :\nDévelopper des applications web\nParticiper aux réunions techniques\nAssurer la maintenance"}
            />
          </p>
        </section>

        {/* 4. PROFIL RECHERCHÉ */}
        <section className="offre-section">
          <h2>4. Profil recherché</h2>
          <p>Précisez les compétences et qualifications souhaitées.</p>

          <p>
            <label htmlFor="competences">Compétences techniques</label>
            <textarea
              id="competences"
              className="offre-form-input"
              rows={4}
              value={form.skills}
              onChange={(e) => modifierChamp("skills", e.target.value)}
              placeholder="Java, React, SQL, Python..."
            />
          </p>

          <p>
            <label htmlFor="profil">Qualifications et profil demandé</label>
            <textarea
              id="profil"
              className="offre-form-input"
              rows={4}
              value={form.profile}
              onChange={(e) => modifierChamp("profile", e.target.value)}
              placeholder={"Un élément par ligne :\nFormation en informatique\nEsprit d'équipe\nBonne communication"}
            />
          </p>
        </section>

        {/* 5. AVANTAGES */}
        <section className="offre-section">
          <h2>5. Avantages proposés</h2>
          <p>Présentez les avantages liés à cette opportunité.</p>

          <p>
            <label htmlFor="avantages">Avantages</label>
            <textarea
              id="avantages"
              className="offre-form-input"
              rows={4}
              value={form.advantages}
              onChange={(e) => modifierChamp("advantages", e.target.value)}
              placeholder={"Un avantage par ligne :\nFormation continue\nPossibilité de télétravail\nÉvolution professionnelle"}
            />
          </p>
        </section>

        {/* MESSAGES */}
        {erreur && (
          <p className="offres-message offres-message--erreur" role="alert">
            {erreur}
          </p>
        )}

        {succes && (
          <p className="offres-message" role="status">
            {succes}
          </p>
        )}

        {/* BOUTON */}
        <button
          type="submit"
          className="button button--primary"
          disabled={loading}
        >
          {loading ? "Publication en cours..." : "Publier mon offre"}
        </button>

      </form>
    </div>
  );
}
