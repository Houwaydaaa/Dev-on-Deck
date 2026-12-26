
import { useEffect, useMemo, useState } from "react";
import type { OffreEmploi } from "../../devondeck/services/offreService";
import { API_BASE_URL, authHeaders } from "../../devondeck/services/api";

// ------------------------------------------------------------
// 1. TYPES
// ------------------------------------------------------------

// Statuts utilisés dans l'interface.
type OfferStatus = "Publiée" | "Suspendue" | "Inconnu";
type StatusFilter = "Toutes" | "Publiée" | "Suspendue";

// Structure réellement renvoyée par le backend Java.
// Attention : les noms des propriétés sont en français.
interface OffreBackend {
  id?: number | null;
  titre?: string | null;
  entreprise?: string | null;
  lieu?: string | null;
  descriptionCourte?: string | null;
  descriptionEntreprise?: string | null;
  typeContrat?: string | null;
  modeTravail?: string | null;
  experience?: string | null;
  duree?: string | null;
  salaire?: string | null;
  statut?: string | null;
  datePublication?: string | null;
  dateLimite?: string | null;
  descriptionDetaillee?: string | null;
  missions?: string | null;
  profilRecherche?: string | null;
  competences?: string | null;
  avantages?: string | null;
}

interface PageOffresBackend {
  content: OffreBackend[];
  number: number;
  size: number;
  totalElements: number;
  totalPages: number;
  last: boolean;
}

// ------------------------------------------------------------
// 2. CONVERSION DES DONNÉES DU BACKEND
// ------------------------------------------------------------

/**
 * Convertit une chaîne renvoyée par le backend en tableau.
 * Les éléments peuvent être séparés par des virgules,
 * des points-virgules, des retours à la ligne ou des |.
 */
function convertirEnListe(value?: string | null): string[] {
  if (!value) return [];

  return value
    .split(/[,;\n|]+/)
    .map((element) => element.trim())
    .filter(Boolean);
}

/**
 * Convertit une offre au format Java vers le format
 * attendu par les composants React.
 *
 * Exemple :
 * titre -> title
 * entreprise -> company
 * lieu -> location
 */
function normaliserOffre(offre: OffreBackend): OffreEmploi {
  return {
    id: offre.id ?? 0,
    title: offre.titre ?? "Offre sans titre",
    description: offre.descriptionCourte ?? "",
    details: offre.descriptionDetaillee ?? "",
    company: offre.entreprise ?? "Organisation non renseignée",
    companyDescription: offre.descriptionEntreprise ?? "",
    location: offre.lieu ?? "Non renseignée",
    contractType: offre.typeContrat ?? "Non renseigné",
    workMode: offre.modeTravail ?? "",
    duration: offre.duree ?? "",
    experience: offre.experience ?? "",
    salary: offre.salaire ?? "",
    status: offre.statut ?? "",
    publishedDate: offre.datePublication ?? "",
    deadline: offre.dateLimite ?? "",
    skills: convertirEnListe(offre.competences),
    missions: convertirEnListe(offre.missions),
    profile: convertirEnListe(offre.profilRecherche),
    advantages: convertirEnListe(offre.avantages),
  };
}

/**
 * Convertit le statut technique du backend en libellé lisible.
 */
function getOfferStatus(status?: string | null): OfferStatus {
  switch (status?.toUpperCase()) {
    case "OUVERTE":
      return "Publiée";
    case "FERMEE":
      return "Suspendue";
    default:
      return "Inconnu";
  }
}

// ------------------------------------------------------------
// 3. REQUÊTES HTTP
// ------------------------------------------------------------

/**
 * Effectue une requête vers les routes administrateur.
 * Le token JWT est ajouté pour vérifier les droits d'accès.
 */
async function adminRequest<T>(
  path: string,
  options: RequestInit = {},
): Promise<T> {
  const response = await fetch(`${API_BASE_URL}${path}`, {
    ...options,
    headers: {
      ...authHeaders(),
      ...(options.headers || {}),
    },
  });

  if (!response.ok) {
    const message = await response.text();
    throw new Error(message || `Erreur serveur (${response.status}).`);
  }

  // Une suppression réussie renvoie HTTP 204 sans contenu.
  if (response.status === 204) {
    return undefined as T;
  }

  return response.json() as Promise<T>;
}

/**
 * Charge toutes les pages d'offres disponibles.
 * Le backend limite chaque page à 50 éléments.
 */
async function chargerToutesLesOffres(): Promise<OffreEmploi[]> {
  const premierePage = await adminRequest<PageOffresBackend>(
    "/api/admin/offres?page=0&size=50",
  );

  // Conversion des offres de la première page.
  const offres = (premierePage.content ?? []).map(normaliserOffre);

  // Chargement des pages suivantes si nécessaire.
  for (let page = 1; page < premierePage.totalPages; page++) {
    const resultat = await adminRequest<PageOffresBackend>(
      `/api/admin/offres?page=${page}&size=50`,
    );

    offres.push(...(resultat.content ?? []).map(normaliserOffre));
  }

  return offres;
}

// ------------------------------------------------------------
// 4. COMPOSANT PRINCIPAL
// ------------------------------------------------------------

export default function GestionOffresAdministrateur() {
  const [offers, setOffers] = useState<OffreEmploi[]>([]);
  const [search, setSearch] = useState("");
  const [statusFilter, setStatusFilter] =
    useState<StatusFilter>("Toutes");

  const [selectedOffer, setSelectedOffer] =
    useState<OffreEmploi | null>(null);

  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [actionMessage, setActionMessage] = useState("");
  const [processingId, setProcessingId] = useState<number | null>(null);

  // ----------------------------------------------------------
  // 5. CHARGEMENT DES OFFRES
  // ----------------------------------------------------------

  async function loadOffers() {
    try {
      setLoading(true);
      setError("");

      const data = await chargerToutesLesOffres();
      setOffers(data);
    } catch (err) {
      setError(
        err instanceof Error
          ? err.message
          : "Impossible de charger les offres.",
      );
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    void loadOffers();
  }, []);

  // ----------------------------------------------------------
  // 6. INDICATEURS
  // ----------------------------------------------------------

  const totalOffers = offers.length;

  const publishedOffers = offers.filter(
    (offer) => getOfferStatus(offer.status) === "Publiée",
  ).length;

  const suspendedOffers = offers.filter(
    (offer) => getOfferStatus(offer.status) === "Suspendue",
  ).length;

  // ----------------------------------------------------------
  // 7. RECHERCHE ET FILTRAGE
  // ----------------------------------------------------------

  const filteredOffers = useMemo(() => {
    const normalizedSearch = search.trim().toLowerCase();

    return offers.filter((offer) => {
      // Les valeurs sont sécurisées avant d'appeler toLowerCase().
      const title = (offer.title ?? "").toLowerCase();
      const company = (offer.company ?? "").toLowerCase();
      const location = (offer.location ?? "").toLowerCase();

      const matchesSearch =
        title.includes(normalizedSearch) ||
        company.includes(normalizedSearch) ||
        location.includes(normalizedSearch);

      const status = getOfferStatus(offer.status);

      const matchesStatus =
        statusFilter === "Toutes" || status === statusFilter;

      return matchesSearch && matchesStatus;
    });
  }, [offers, search, statusFilter]);

  // ----------------------------------------------------------
  // 8. MODIFICATION DU STATUT
  // ----------------------------------------------------------

  /**
   * Publie ou suspend une offre dans PostgreSQL.
   */
  async function updateOfferStatus(
    id: number,
    newStatus: "OUVERTE" | "FERMEE",
  ) {
    try {
      setProcessingId(id);
      setError("");
      setActionMessage("");

      await adminRequest(`/api/admin/offres/${id}/statut`, {
        method: "PATCH",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({ status: newStatus }),
      });

      // Recharge les données réellement enregistrées.
      await loadOffers();

      // Actualise aussi l'offre ouverte dans la fenêtre de détails.
      setSelectedOffer((current) =>
        current?.id === id
          ? { ...current, status: newStatus }
          : current,
      );

      setActionMessage(
        newStatus === "OUVERTE"
          ? "L'offre a été publiée avec succès."
          : "L'offre a été suspendue avec succès.",
      );
    } catch (err) {
      setError(
        err instanceof Error
          ? err.message
          : "La modification du statut a échoué.",
      );
    } finally {
      setProcessingId(null);
    }
  }

  // ----------------------------------------------------------
  // 9. SUPPRESSION D'UNE OFFRE
  // ----------------------------------------------------------

  /**
   * Le backend supprime l'offre si elle n'a aucune candidature.
   * Sinon, il la ferme pour conserver l'historique.
   */
  async function deleteOffer(id: number) {
    const confirmed = window.confirm(
      "Voulez-vous vraiment supprimer cette offre ? Si elle possède des candidatures, elle sera suspendue pour conserver leur historique.",
    );

    if (!confirmed) return;

    try {
      setProcessingId(id);
      setError("");
      setActionMessage("");

      await adminRequest(`/api/admin/offres/${id}`, {
        method: "DELETE",
      });

      await loadOffers();

      setSelectedOffer((current) =>
        current?.id === id ? null : current,
      );

      setActionMessage(
        "L'opération sur l'offre a été effectuée avec succès.",
      );
    } catch (err) {
      setError(
        err instanceof Error
          ? err.message
          : "La suppression de l'offre a échoué.",
      );
    } finally {
      setProcessingId(null);
    }
  }

  // ----------------------------------------------------------
  // 10. AFFICHAGE
  // ----------------------------------------------------------

  return (
    <main className="admin-offers-page">
      <header className="page-heading">
        <span className="eyebrow">ESPACE ADMINISTRATEUR</span>
        <h1>Gestion des offres</h1>
        <p>
          Consultez, contrôlez et gérez les offres publiées sur la plateforme.
        </p>
      </header>

      {/* INDICATEURS RÉELS */}

      <section className="admin-offers-summary">
        <article className="admin-offers-stat">
          <span className="admin-offers-stat-label">Total des offres</span>
          <strong>{totalOffers}</strong>
          <span className="admin-offers-stat-detail">
            Offres enregistrées
          </span>
        </article>

        <article className="admin-offers-stat">
          <span className="admin-offers-stat-label">Offres publiées</span>
          <strong>{publishedOffers}</strong>
          <span className="admin-offers-stat-detail">
            Visibles sur la plateforme
          </span>
        </article>

        <article className="admin-offers-stat">
          <span className="admin-offers-stat-label">Offres suspendues</span>
          <strong>{suspendedOffers}</strong>
          <span className="admin-offers-stat-detail">
            Fermées par l'organisation ou l'administration
          </span>
        </article>
      </section>

      {/* TABLEAU DES OFFRES */}

      <section className="admin-offers-list-panel">
        <div className="admin-offers-list-heading">
          <div>
            <h2>Liste des offres</h2>
            <p>Recherchez et gérez les offres de la plateforme.</p>
          </div>

          <span className="admin-offers-count">
            {filteredOffers.length} résultat(s)
          </span>
        </div>

        <div className="admin-offers-toolbar">
          <input
            type="search"
            value={search}
            onChange={(event) => setSearch(event.target.value)}
            placeholder="Rechercher une offre ou une organisation..."
            aria-label="Rechercher une offre"
          />

          <select
            value={statusFilter}
            onChange={(event) =>
              setStatusFilter(event.target.value as StatusFilter)
            }
            aria-label="Filtrer les offres par statut"
          >
            <option value="Toutes">Tous les statuts</option>
            <option value="Publiée">Publiées</option>
            <option value="Suspendue">Suspendues</option>
          </select>
        </div>

        {/* Messages de chargement et d'erreur */}

        {loading && (
          <p className="admin-offers-empty">
            Chargement des offres...
          </p>
        )}

        {!loading && error && (
          <div className="admin-offers-empty">
            <p>{error}</p>
            <button type="button" onClick={() => void loadOffers()}>
              Réessayer
            </button>
          </div>
        )}

        {!loading && !error && actionMessage && (
          <p className="admin-offers-demo-note">{actionMessage}</p>
        )}

        {!loading && !error && (
          <div className="admin-offers-table-wrap">
            <table className="admin-offers-table">
              <thead>
                <tr>
                  <th>Offre</th>
                  <th>Organisation</th>
                  <th>Localisation</th>
                  <th>Contrat</th>
                  <th>Date</th>
                  <th>Statut</th>
                  <th>Actions</th>
                </tr>
              </thead>

              <tbody>
                {filteredOffers.map((offer) => {
                  const status = getOfferStatus(offer.status);
                  const isProcessing = processingId === offer.id;

                  return (
                    <tr key={offer.id}>
                      <td>
                        <strong>{offer.title || "Sans titre"}</strong>
                      </td>

                      <td>{offer.company || "Non renseignée"}</td>

                      <td>{offer.location || "Non renseignée"}</td>

                      <td>{offer.contractType || "Non renseigné"}</td>

                      <td>{offer.publishedDate || "—"}</td>

                      <td>
                        <span
                          className={`admin-offers-status ${
                            status === "Publiée" ? "published" : "pending"
                          }`}
                        >
                          {status}
                        </span>
                      </td>

                      <td>
                        <div className="admin-offers-actions">
                          <button
                            type="button"
                            onClick={() => setSelectedOffer(offer)}
                          >
                            Détails
                          </button>

                          {status !== "Publiée" && (
                            <button
                              type="button"
                              className="admin-offer-approve"
                              disabled={isProcessing}
                              onClick={() =>
                                void updateOfferStatus(offer.id, "OUVERTE")
                              }
                            >
                              Publier
                            </button>
                          )}

                          {status === "Publiée" && (
                            <button
                              type="button"
                              className="admin-offer-reject"
                              disabled={isProcessing}
                              onClick={() =>
                                void updateOfferStatus(offer.id, "FERMEE")
                              }
                            >
                              Suspendre
                            </button>
                          )}

                          <button
                            type="button"
                            className="admin-offer-delete"
                            disabled={isProcessing}
                            onClick={() => void deleteOffer(offer.id)}
                          >
                            Supprimer
                          </button>
                        </div>
                      </td>
                    </tr>
                  );
                })}

                {filteredOffers.length === 0 && (
                  <tr>
                    <td colSpan={7} className="admin-offers-empty">
                      Aucune offre ne correspond à votre recherche.
                    </td>
                  </tr>
                )}
              </tbody>
            </table>
          </div>
        )}
      </section>

      {/* FENÊTRE DES DÉTAILS */}

      {selectedOffer && (
        <div
          className="admin-modal-backdrop"
          role="presentation"
          onClick={() => setSelectedOffer(null)}
        >
          <section
            className="admin-offer-modal"
            role="dialog"
            aria-modal="true"
            aria-labelledby="offer-modal-title"
            onClick={(event) => event.stopPropagation()}
          >
            <div className="admin-modal-heading">
              <h2 id="offer-modal-title">Détails de l'offre</h2>

              <button
                type="button"
                onClick={() => setSelectedOffer(null)}
                aria-label="Fermer la fenêtre"
              >
                ×
              </button>
            </div>

            <h3>{selectedOffer.title}</h3>

            <p>
              <strong>Organisation :</strong> {selectedOffer.company}
            </p>

            <p>
              <strong>Localisation :</strong> {selectedOffer.location}
            </p>

            <p>
              <strong>Type de contrat :</strong> {selectedOffer.contractType}
            </p>

            <p>
              <strong>Mode de travail :</strong>{" "}
              {selectedOffer.workMode || "Non précisé"}
            </p>

            <p>
              <strong>Expérience :</strong>{" "}
              {selectedOffer.experience || "Non précisée"}
            </p>

            <p>
              <strong>Durée :</strong>{" "}
              {selectedOffer.duration || "Non précisée"}
            </p>

            <p>
              <strong>Salaire :</strong>{" "}
              {selectedOffer.salary || "Non précisé"}
            </p>

            <p>
              <strong>Date de publication :</strong>{" "}
              {selectedOffer.publishedDate || "Non précisée"}
            </p>

            <p>
              <strong>Date limite :</strong>{" "}
              {selectedOffer.deadline || "Non précisée"}
            </p>

            <p>
              <strong>Statut :</strong>{" "}
              {getOfferStatus(selectedOffer.status)}
            </p>

            <div>
              <strong>Description :</strong>
              <p>{selectedOffer.description || "Aucune description."}</p>
            </div>

            {selectedOffer.details && (
              <div>
                <strong>Description détaillée :</strong>
                <p>{selectedOffer.details}</p>
              </div>
            )}

            {selectedOffer.skills?.length > 0 && (
              <div>
                <strong>Compétences :</strong>
                <p>{selectedOffer.skills.join(", ")}</p>
              </div>
            )}

            {selectedOffer.missions?.length > 0 && (
              <div>
                <strong>Missions :</strong>
                <ul>
                  {selectedOffer.missions.map((mission, index) => (
                    <li key={index}>{mission}</li>
                  ))}
                </ul>
              </div>
            )}

            {selectedOffer.profile?.length > 0 && (
              <div>
                <strong>Profil recherché :</strong>
                <ul>
                  {selectedOffer.profile.map((item, index) => (
                    <li key={index}>{item}</li>
                  ))}
                </ul>
              </div>
            )}

            {selectedOffer.advantages?.length > 0 && (
              <div>
                <strong>Avantages :</strong>
                <ul>
                  {selectedOffer.advantages.map((item, index) => (
                    <li key={index}>{item}</li>
                  ))}
                </ul>
              </div>
            )}

            <button
              type="button"
              className="admin-modal-close"
              onClick={() => setSelectedOffer(null)}
            >
              Fermer
            </button>
          </section>
        </div>
      )}
    </main>
  );
}
