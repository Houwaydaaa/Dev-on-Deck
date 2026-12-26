
import { useEffect, useState } from "react";
import { Link } from "@tanstack/react-router";
import { obtenirDeveloppeur } from "./developpeurService";
import type { Developpeur } from "./types";
import "./DeveloppeursPage.css";

import { Button } from "@/components/ui/button";
import { useWorkspacePanels } from "../components/WorkspacePanels";
import { envoyerNotification } from "../services/communication";
import { useAuth } from "../context/AuthContext";
import { API_BASE_URL } from "../services/api";

interface Props {
  id: number;
}

// Convertit le chemin de la photo en URL complète.
function obtenirUrlPhoto(photoUrl?: string | null): string {
  if (!photoUrl) return "";

  if (
    photoUrl.startsWith("http://") ||
    photoUrl.startsWith("https://")
  ) {
    return photoUrl;
  }

  return `${API_BASE_URL.replace(/\/$/, "")}/${photoUrl.replace(/^\//, "")}`;
}

export default function DeveloppeurDetailsPage({ id }: Props) {
  const ouvrirPanel = useWorkspacePanels();
  const { user } = useAuth();

  const [notification, setNotification] = useState("");
  const [afficherNotification, setAfficherNotification] = useState(false);
  const [retourNotification, setRetourNotification] = useState("");
  const [envoiNotification, setEnvoiNotification] = useState(false);

  const [profil, setProfil] = useState<Developpeur | null>(null);
  const [chargement, setChargement] = useState(true);
  const [erreur, setErreur] = useState("");

  // Chargement du profil depuis le backend.
  useEffect(() => {
    let actif = true;

    async function charger() {
      setChargement(true);
      setErreur("");

      try {
        const resultat = await obtenirDeveloppeur(id);

        if (actif) {
          setProfil(resultat);
        }
      } catch (error) {
        if (actif) {
          setErreur(
            error instanceof Error
              ? error.message
              : "Impossible de charger le profil.",
          );
        }
      } finally {
        if (actif) {
          setChargement(false);
        }
      }
    }

    void charger();

    return () => {
      actif = false;
    };
  }, [id]);

  // Envoi d'une notification au développeur.
  async function notifier() {
    if (!profil?.utilisateurId || !notification.trim()) return;

    setEnvoiNotification(true);

    try {
      await envoyerNotification(
        profil.utilisateurId,
        notification.trim(),
      );

      setNotification("");
      setAfficherNotification(false);
      setRetourNotification("Notification envoyée.");
    } catch (error) {
      setRetourNotification(
        error instanceof Error
          ? error.message
          : "Envoi impossible.",
      );
    } finally {
      setEnvoiNotification(false);
    }
  }

  if (chargement) {
    return (
      <main className="developpeurs-page">
        <p>Chargement du profil...</p>
      </main>
    );
  }

  if (erreur) {
    return (
      <main className="developpeurs-page">
        <p role="alert">{erreur}</p>
      </main>
    );
  }

  if (!profil) {
    return (
      <main className="developpeurs-page">
        <p>Profil introuvable.</p>
      </main>
    );
  }

  const competences = [
    ...(profil.competencesPrincipales || []),
    ...(profil.competencesSupplementaires || []),
  ].filter(Boolean);

  const nomComplet =
    `${profil.prenom || ""} ${profil.nom || ""}`.trim();

  const initiales =
    `${profil.prenom?.[0] || "?"}${profil.nom?.[0] || ""}`.toUpperCase();

  const photo = obtenirUrlPhoto(profil.photoUrl);

  return (
    <main className="developpeurs-page">
      <p>
        <Link to="/organisation/developpeurs">
          ← Retour aux développeurs
        </Link>
      </p>

      <article className="developpeur-card">
        {/* Photo et identité du développeur */}
        <div className="developpeur-card-top">
          {photo ? (
            <img
              className="developpeur-avatar-image"
              src={photo}
              alt={`Photo de ${nomComplet}`}
              onError={(event) => {
                // Si la photo est inaccessible, on affiche les initiales.
                event.currentTarget.style.display = "none";
              }}
            />
          ) : (
            <div
              className="developpeur-avatar developpeur-avatar-details"
              aria-label={`Initiales de ${nomComplet}`}
            >
              {initiales}
            </div>
          )}

          <div>
            <h1>{nomComplet}</h1>
            <p className="developpeur-title">
              {profil.titreProfessionnel || "Développeur"}
            </p>

            {profil.ville && (
              <p className="developpeur-city">{profil.ville}</p>
            )}
          </div>
        </div>

        {/* Actions de communication réservées aux organisations */}
        {user?.role === "organisation" && profil.utilisateurId && (
          <>
            <div className="communication-actions">
              <Button
                onClick={() =>
                  ouvrirPanel("messages", {
                    id: profil.utilisateurId!,
                    nom: nomComplet,
                  })
                }
              >
                Envoyer un message
              </Button>

              <Button
                variant="outline"
                onClick={() =>
                  setAfficherNotification(!afficherNotification)
                }
              >
                Notifier
              </Button>
            </div>

            {afficherNotification && (
              <form
                className="communication-notification"
                onSubmit={(event) => {
                  event.preventDefault();
                  void notifier();
                }}
              >
                <textarea
                  aria-label="Notification"
                  value={notification}
                  onChange={(event) =>
                    setNotification(event.target.value)
                  }
                  maxLength={400}
                  placeholder="Votre notification"
                />

                <Button
                  type="submit"
                  disabled={
                    envoiNotification || !notification.trim()
                  }
                >
                  {envoiNotification
                    ? "Envoi..."
                    : "Envoyer la notification"}
                </Button>
              </form>
            )}

            {retourNotification && (
              <p role="status">{retourNotification}</p>
            )}
          </>
        )}

        {/* Biographie */}
        {profil.bio && (
          <section>
            <h2>Biographie</h2>
            <p>{profil.bio}</p>
          </section>
        )}

        {/* Description */}
        {profil.description && (
          <section>
            <h2>Description</h2>
            <p>{profil.description}</p>
          </section>
        )}

        {/* Compétences */}
        <section>
          <h2>Compétences</h2>

          <div className="developpeur-skills">
            {competences.length > 0 ? (
              competences.map((competence, index) => (
                <span key={`${competence}-${index}`}>
                  {competence}
                </span>
              ))
            ) : (
              <p>Aucune compétence renseignée.</p>
            )}
          </div>
        </section>

        {/* Expériences professionnelles */}
        {profil.experiencesProfessionnelles?.length > 0 && (
          <section>
            <h2>Expériences professionnelles</h2>

            <ul>
              {profil.experiencesProfessionnelles.map(
                (experience, index) => (
                  <li key={index}>{experience}</li>
                ),
              )}
            </ul>
          </section>
        )}

        {/* Portfolio */}
        {profil.portfolioUrl && (
          <p>
            Portfolio :{" "}
            <a
              href={profil.portfolioUrl}
              target="_blank"
              rel="noopener noreferrer"
            >
              Consulter le portfolio
            </a>
          </p>
        )}
      </article>
    </main>
  );
}
