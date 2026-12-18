import { useEffect, useState } from "react";
import { Link } from "@tanstack/react-router";
import { obtenirDeveloppeur } from "./developpeurService";
import type { Developpeur } from "./types";
import "./DeveloppeursPage.css";
import { Button } from "@/components/ui/button";
import { useWorkspacePanels } from "../components/WorkspacePanels";
import { envoyerNotification } from "../services/communication";
import { useAuth } from "../context/AuthContext";

interface Props {
  id: number;
}

export default function DeveloppeurDetailsPage({ id }: Props) {
  const ouvrirPanel = useWorkspacePanels();
  const { user } = useAuth();
  const [notification, setNotification] = useState("");
  const [afficherNotification, setAfficherNotification] = useState(false);
  const [retourNotification, setRetourNotification] = useState("");
  const [envoiNotification, setEnvoiNotification] = useState(false);
  async function notifier() {
    if (!profil?.utilisateurId || !notification.trim()) return;
    setEnvoiNotification(true);
    try {
      await envoyerNotification(profil.utilisateurId, notification.trim());
      setNotification("");
      setAfficherNotification(false);
      setRetourNotification("Notification envoyée.");
    } catch (e) {
      setRetourNotification(e instanceof Error ? e.message : "Envoi impossible.");
    } finally { setEnvoiNotification(false); }
  }
  const [profil, setProfil] = useState<Developpeur | null>(null);
  const [chargement, setChargement] = useState(true);
  const [erreur, setErreur] = useState("");

  useEffect(() => {
    let actif = true;

    async function charger() {
      setChargement(true);
      setErreur("");

      try {
        const resultat = await obtenirDeveloppeur(id);
        if (actif) setProfil(resultat);
      } catch (error) {
        if (actif) {
          setErreur(error instanceof Error ? error.message : "Impossible de charger le profil.");
        }
      } finally {
        if (actif) setChargement(false);
      }
    }

    void charger();
    return () => { actif = false; };
  }, [id]);

  if (chargement) return <main className="developpeurs-page"><p>Chargement du profil...</p></main>;
  if (erreur) return <main className="developpeurs-page"><p role="alert">{erreur}</p></main>;
  if (!profil) return <main className="developpeurs-page"><p>Profil introuvable.</p></main>;

  const competences = [
    ...profil.competencesPrincipales,
    ...profil.competencesSupplementaires,
  ].filter(Boolean);

  return (
    <main className="developpeurs-page">
      <p><Link to="/organisation/developpeurs">← Retour aux développeurs</Link></p>

      <article className="developpeur-card">
        <div className="developpeur-card-top">
          <div className="developpeur-avatar" aria-hidden="true">
            {(profil.prenom?.[0] || "?").toUpperCase()}
            {(profil.nom?.[0] || "").toUpperCase()}
          </div>
          <div>
            <h1>{profil.prenom} {profil.nom}</h1>
            <p>{profil.titreProfessionnel || "Développeur"}</p>
            {profil.ville && <p>{profil.ville}</p>}
          </div>
        </div>

        {user?.role === "organisation" && profil.utilisateurId && <>
          <div className="communication-actions">
            <Button onClick={() => ouvrirPanel("messages", { id: profil.utilisateurId!, nom: profil.prenom + " " + profil.nom })}>Envoyer un message</Button>
            <Button variant="outline" onClick={() => setAfficherNotification(!afficherNotification)}>Notifier</Button>
          </div>
          {afficherNotification && <form className="communication-notification" onSubmit={e => { e.preventDefault(); void notifier(); }}>
            <textarea aria-label="Notification" value={notification} onChange={e => setNotification(e.target.value)} maxLength={400} placeholder="Votre notification" />
            <Button type="submit" disabled={envoiNotification || !notification.trim()}>Envoyer la notification</Button>
          </form>}
          {retourNotification && <p role="status">{retourNotification}</p>}
        </>}
        {profil.bio && <section><h2>Biographie</h2><p>{profil.bio}</p></section>}
        {profil.description && <section><h2>Description</h2><p>{profil.description}</p></section>}

        <section>
          <h2>Compétences</h2>
          <div className="developpeur-skills">
            {competences.length > 0
              ? competences.map((competence, index) => <span key={`${competence}-${index}`}>{competence}</span>)
              : <p>Aucune compétence renseignée.</p>}
          </div>
        </section>

        {profil.experiencesProfessionnelles?.length > 0 && (
          <section>
            <h2>Expériences professionnelles</h2>
            <ul>
              {profil.experiencesProfessionnelles.map((experience, index) => (
                <li key={index}>{experience}</li>
              ))}
            </ul>
          </section>
        )}

        {profil.portfolioUrl && (
          <p>
            Portfolio : <a href={profil.portfolioUrl} target="_blank" rel="noreferrer">
              Consulter le portfolio
            </a>
          </p>
        )}
      </article>
    </main>
  );
}
