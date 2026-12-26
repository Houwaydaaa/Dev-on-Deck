import { useEffect, useState } from "react";
import { Link } from "@tanstack/react-router";

import { getOffreById } from "../services/offreService";
import type { Offre } from "../offres/types";

import "./PublicDetails.css";

interface Props {
  id: number;
}

function texte(valeur: unknown): string {
  if (valeur === null || valeur === undefined) return "";
  return String(valeur);
}

function liste(valeur: unknown): string[] {
  if (Array.isArray(valeur)) {
    return valeur.map((element) => texte(element).trim()).filter(Boolean);
  }

  if (typeof valeur === "string") {
    return valeur.split(/\r?\n/).map((element) => element.trim()).filter(Boolean);
  }

  return [];
}

function convertirOffre(donnees: unknown): Offre {
  const data = donnees as Record<string, unknown>;

  return {
    id: Number(data["id"]),
    title: texte(data["titre"] ?? data["title"]),
    description: texte(data["descriptionCourte"] ?? data["description"]),
    details: texte(data["descriptionDetaillee"] ?? data["details"]),
    company: texte(data["entreprise"] ?? data["company"]),
    companyDescription: texte(data["descriptionEntreprise"] ?? data["companyDescription"]),
    location: texte(data["lieu"] ?? data["location"]),
    contractType: texte(data["typeContrat"] ?? data["contractType"]),
    workMode: texte(data["modeTravail"] ?? data["workMode"]),
    duration: texte(data["duree"] ?? data["duration"]),
    experience: texte(data["experience"]),
    salary: texte(data["salaire"] ?? data["salary"]),
    status: texte(data["statut"] ?? data["status"]),
    publishedDate: texte(data["datePublication"] ?? data["publishedDate"]),
    deadline: texte(data["dateLimite"] ?? data["deadline"]),
    skills: liste(data["competences"] ?? data["skills"]),
    missions: liste(data["missions"]),
    profile: liste(data["profilRecherche"] ?? data["profile"]),
    advantages: liste(data["avantages"] ?? data["advantages"]),
  };
}

function SectionListe({
  titre,
  elements,
}: {
  titre: string;
  elements: string[];
}) {
  if (elements.length === 0) return null;

  return (
    <section>
      <h2>{titre}</h2>
      <ul>
        {elements.map((element, index) => (
          <li key={`${index}-${element}`}>{element}</li>
        ))}
      </ul>
    </section>
  );
}

export default function PublicOffreDetailsPage({ id }: Props) {
  const [offre, setOffre] = useState<Offre | null>(null);
  const [chargement, setChargement] = useState(true);
  const [erreur, setErreur] = useState("");

  useEffect(() => {
    let actif = true;

    async function charger() {
      setChargement(true);
      setErreur("");
      setOffre(null);

      try {
        const resultat = await getOffreById(id);
        if (actif) setOffre(convertirOffre(resultat));
      } catch (error) {
        if (actif) {
          setErreur(
            error instanceof Error
              ? error.message
              : "Impossible de charger cette offre.",
          );
        }
      } finally {
        if (actif) setChargement(false);
      }
    }

    void charger();

    return () => {
      actif = false;
    };
  }, [id]);

  if (chargement) {
    return (
      <main className="page offres-page">
        <p role="status">Chargement de l'offre...</p>
      </main>
    );
  }

  if (erreur || !offre) {
    return (
      <main className="page offres-page">
        <div className="public-offre-details">
          <p role="alert">{erreur || "Offre introuvable."}</p>
          <Link to="/offres" className="button button--primary">
            Retour aux offres
          </Link>
        </div>
      </main>
    );
  }

  return (
    <main className="page offres-page">
      <article className="public-offre-details">
        <Link to="/offres" className="button">
          ← Retour aux offres
        </Link>

        <header>
          <p>{offre["company"]}</p>
          <h1>{offre["title"]}</h1>
          <p>
            {offre["location"]}
            {offre["workMode"] ? ` · ${offre["workMode"]}` : ""}
          </p>
          <p><strong>Type de contrat :</strong> {offre["contractType"] || "Non précisé"}</p>
          {offre["status"] && <p><strong>Statut :</strong> {offre["status"]}</p>}
        </header>

        <section>
          <h2>Description du poste</h2>
          <p>{offre["description"] || "Aucune description courte disponible."}</p>
          {offre["details"] && <p>{offre["details"]}</p>}
        </section>

        {offre["companyDescription"] && (
          <section>
            <h2>À propos de l'entreprise</h2>
            <p>{offre["companyDescription"]}</p>
          </section>
        )}

        <section>
          <h2>Informations sur l'offre</h2>
          <p><strong>Expérience :</strong> {offre["experience"] || "Non précisée"}</p>
          <p><strong>Durée :</strong> {offre["duration"] || "Non précisée"}</p>
          <p><strong>Salaire :</strong> {offre["salary"] || "Non précisé"}</p>
          <p><strong>Date de publication :</strong> {offre["publishedDate"] || "Non précisée"}</p>
          <p><strong>Date limite :</strong> {offre["deadline"] || "Non précisée"}</p>
        </section>

        <SectionListe titre="Missions principales" elements={offre["missions"]} />
        <SectionListe titre="Profil recherché" elements={offre["profile"]} />
        <SectionListe titre="Compétences demandées" elements={offre["skills"]} />
        <SectionListe titre="Avantages" elements={offre["advantages"]} />

        <div className="public-offre-details__action">
          <p>Cette offre vous intéresse ? Connectez-vous pour continuer.</p>
          <Link to="/connexion" className="button button--primary">
            Se connecter pour postuler
          </Link>
        </div>
      </article>
    </main>
  );
}

