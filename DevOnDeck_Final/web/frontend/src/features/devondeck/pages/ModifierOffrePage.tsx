
import { useEffect, useState, type FormEvent } from "react";
import { Link } from "@tanstack/react-router";
import {
  getOffreById,
  modifierOffre,
  type OffreEmploi,
} from "../services/offreService";
import "../styles/offres.pages.css";

interface ModifierOffrePageProps {
  id: number;
}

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

type FormulaireOffre = typeof formulaireInitial;

function convertirDatePourFormulaire(date: string): string {
  if (!date) return "";

  // Date déjà au format ISO yyyy-MM-dd
  if (/^\d{4}-\d{2}-\d{2}$/.test(date)) {
    return date;
  }

  // Date au format dd/MM/yyyy
  const morceaux = date.split("/");

  if (morceaux.length === 3) {
  const [jour, mois, annee] = morceaux;

  if (!jour || !mois || !annee) {
    return "";
  }

  return `${annee}-${mois.padStart(2, "0")}-${jour.padStart(2, "0")}`;
}

  return "";
}

function convertirOffreEnFormulaire(offre: OffreEmploi): FormulaireOffre {
  return {
    title: offre.title ?? "",
    location: offre.location ?? "",
    description: offre.description ?? "",
    companyDescription: offre.companyDescription ?? "",
    contractType: offre.contractType ?? "",
    workMode: offre.workMode ?? "",
    experience: offre.experience ?? "",
    duration: offre.duration ?? "",
    salary: offre.salary ?? "",
    deadline: convertirDatePourFormulaire(offre.deadline ?? ""),
    details: offre.details ?? "",
    missions: (offre.missions ?? []).join("\n"),
    profile: (offre.profile ?? []).join("\n"),
    skills: (offre.skills ?? []).join(", "),
    advantages: (offre.advantages ?? []).join("\n"),
  };
}

export default function ModifierOffrePage({
  id,
}: ModifierOffrePageProps) {
  const [form, setForm] = useState<FormulaireOffre>(formulaireInitial);
  const [loading, setLoading] = useState(true);
  const [enregistrement, setEnregistrement] = useState(false);
  const [erreur, setErreur] = useState("");
  const [succes, setSucces] = useState("");

  useEffect(() => {
    let actif = true;

    async function chargerOffre() {
      setLoading(true);
      setErreur("");

      try {
        const offre = await getOffreById(id);

        if (actif) {
          setForm(convertirOffreEnFormulaire(offre));
        }
      } catch (error) {
        if (actif) {
          setErreur(
            error instanceof Error
              ? error.message
              : "Impossible de récupérer cette offre."
          );
        }
      } finally {
        if (actif) {
          setLoading(false);
        }
      }
    }

    void chargerOffre();

    return () => {
      actif = false;
    };
  }, [id]);

  function modifierChamp(champ: keyof FormulaireOffre, valeur: string) {
    setForm((ancien) => ({
      ...ancien,
      [champ]: valeur,
    }));
  }

  async function envoyer(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setErreur("");
    setSucces("");
    setEnregistrement(true);

    try {
      await modifierOffre(id, {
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

      setSucces("Les modifications ont été enregistrées avec succès !");
    } catch (error) {
      setErreur(
        error instanceof Error
          ? error.message
          : "Impossible de modifier cette offre."
      );
    } finally {
      setEnregistrement(false);
    }
  }

  if (loading) {
    return (
      <div className="page offres-page">
        <p className="offres-message">Chargement de l'offre...</p>
      </div>
    );
  }

  if (erreur && !form.title) {
    return (
      <div className="page offres-page">
        <p className="offres-message offres-message--erreur" role="alert">
          {erreur}
        </p>
        <Link to="/organisation/offres" className="offre-back">
          Retour à mes offres
        </Link>
      </div>
    );
  }

  return (
    <div className="page offres-page">
      <div className="page-heading">
        <span className="eyebrow">ESPACE ORGANISATION</span>
        <h1>Modifier une offre</h1>
        <p>
          Modifiez les informations de votre offre et enregistrez
          vos changements.
        </p>
      </div>

      <Link to="/organisation/offres" className="offre-back">
        ← Retour à mes offres
      </Link>

      <form className="offre-main" onSubmit={envoyer}>
        {/* 1. INFORMATIONS GÉNÉRALES */}
        <section className="offre-section">
          <h2>1. Informations générales</h2>
          <p>Modifiez le poste et les conditions proposées.</p>

          <p>
            <label htmlFor="titre">Titre du poste *</label>
            <input
              id="titre"
              className="offre-form-input"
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
              value={form.deadline}
              onChange={(e) => modifierChamp("deadline", e.target.value)}
            />
          </p>
        </section>

        {/* 2. DESCRIPTION */}
        <section className="offre-section">
          <h2>2. Description de l'offre</h2>
          <p>Présentez votre opportunité aux développeurs.</p>

          <p>
            <label htmlFor="description">Description courte *</label>
            <textarea
              id="description"
              className="offre-form-input"
              required
              rows={3}
              value={form.description}
              onChange={(e) => modifierChamp("description", e.target.value)}
              placeholder="Présentez brièvement le poste..."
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
              placeholder="Présentez votre entreprise..."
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
              placeholder="Ajoutez les détails du poste..."
            />
          </p>
        </section>

        {/* 3. MISSIONS */}
        <section className="offre-section">
          <h2>3. Missions et responsabilités</h2>
          <p>Modifiez les principales missions du poste.</p>

          <p>
            <label htmlFor="missions">Missions principales</label>
            <textarea
              id="missions"
              className="offre-form-input"
              rows={5}
              value={form.missions}
              onChange={(e) => modifierChamp("missions", e.target.value)}
              placeholder="Une mission par ligne..."
            />
          </p>
        </section>

        {/* 4. PROFIL RECHERCHÉ */}
        <section className="offre-section">
          <h2>4. Profil recherché</h2>
          <p>Modifiez les compétences et qualifications demandées.</p>

          <p>
            <label htmlFor="competences">Compétences techniques</label>
            <textarea
              id="competences"
              className="offre-form-input"
              rows={4}
              value={form.skills}
              onChange={(e) => modifierChamp("skills", e.target.value)}
              placeholder="Java, React, SQL..."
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
              placeholder="Un élément par ligne..."
            />
          </p>
        </section>

        {/* 5. AVANTAGES */}
        <section className="offre-section">
          <h2>5. Avantages proposés</h2>
          <p>Modifiez les avantages liés à cette opportunité.</p>

          <p>
            <label htmlFor="avantages">Avantages</label>
            <textarea
              id="avantages"
              className="offre-form-input"
              rows={4}
              value={form.advantages}
              onChange={(e) => modifierChamp("advantages", e.target.value)}
              placeholder="Un avantage par ligne..."
            />
          </p>
        </section>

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

        <button
          type="submit"
          className="button button--primary"
          disabled={enregistrement}
        >
          {enregistrement
            ? "Enregistrement en cours..."
            : "Enregistrer les modifications"}
        </button>
      </form>
    </div>
  );
}
