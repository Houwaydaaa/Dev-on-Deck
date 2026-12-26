import { useEffect, useState } from "react";
import { Link } from "@tanstack/react-router";
import { useAuth } from "../../devondeck/context/AuthContext";
import Icon from "../../devondeck/components/Icon";
import { API_BASE_URL, authHeaders } from "../../devondeck/services/api";

/**
 * Structure des statistiques retournées par le backend.
 * Les propriétés correspondent au DTO StatistiquesAdministrateurResponse.
 */
interface StatistiquesAdministrateur {
  totalUsers: number;
  developers: number;
  organizations: number;
  administrators: number;
  totalOffers: number;
  publishedOffers: number;
  suspendedOffers: number;
  totalApplications: number;
  monthlyRegistrations: {
    month: string;
    users: number;
  }[];
}

const quickLinks = [
  {
    title: "Gestion des comptes",
    description: "Consulter et gérer les comptes développeurs et organisations.",
    to: "/administrateur/comptes",
    icon: "users" as const,
  },
  {
    title: "Gestion des offres",
    description: "Vérifier les offres publiées sur la plateforme.",
    to: "/administrateur/offres",
    icon: "briefcase" as const,
  },
  {
    title: "Statistiques",
    description: "Suivre les indicateurs et l'évolution de DevOnDeck.",
    to: "/administrateur/statistiques",
    icon: "chart" as const,
  },
];

export default function EspaceAdministrateur() {
  const { user } = useAuth();
  const firstName = user?.displayName || "Administrateur";

  // Statistiques chargées depuis le backend.
  const [statistics, setStatistics] = useState<StatistiquesAdministrateur | null>(null);

  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  /**
   * Récupération des statistiques réelles.
   * Le token JWT est transmis avec authHeaders().
   */
  useEffect(() => {
    let cancelled = false;

    async function chargerStatistiques() {
      try {
        setLoading(true);
        setError("");

        const response = await fetch(`${API_BASE_URL}/api/admin/statistiques`, {
          method: "GET",
          headers: authHeaders(),
        });

        if (!response.ok) {
          throw new Error(`Impossible de charger les statistiques (HTTP ${response.status}).`);
        }

        const data: StatistiquesAdministrateur = await response.json();

        if (!cancelled) {
          setStatistics(data);
        }
      } catch (err) {
        if (!cancelled) {
          setError(
            err instanceof Error ? err.message : "Une erreur est survenue lors du chargement.",
          );
        }
      } finally {
        if (!cancelled) {
          setLoading(false);
        }
      }
    }

    chargerStatistiques();

    return () => {
      cancelled = true;
    };
  }, []);

  /**
   * Les quatre cartes affichent uniquement des données réelles.
   */
  const stats = statistics
    ? [
        {
          label: "Comptes utilisateurs",
          value: statistics.totalUsers,
          detail: `${statistics.developers} développeurs`,
          icon: "users" as const,
          tone: "violet",
        },
        {
          label: "Organisations",
          value: statistics.organizations,
          detail: "Organisations enregistrées",
          icon: "building" as const,
          tone: "rose",
        },
        {
          label: "Offres publiées",
          value: statistics.publishedOffers,
          detail: `Sur ${statistics.totalOffers} offres`,
          icon: "briefcase" as const,
          tone: "peach",
        },
        {
          label: "Candidatures",
          value: statistics.totalApplications,
          detail: "Total des candidatures",
          icon: "activity" as const,
          tone: "blue",
        },
      ]
    : [];

  return (
    <div className="page admin-dashboard">
      {/* En-tête de bienvenue */}
      <div className="page-heading admin-page-heading">
        <span className="eyebrow">ESPACE ADMINISTRATEUR</span>

        <h1>
          Bienvenue, {firstName}
          <span className="heading-dot">.</span>
        </h1>

        <p>Gérez et supervisez les comptes, les offres et l'activité de la plateforme DevOnDeck.</p>
      </div>

      {/* Bloc de bienvenue : design conservé */}
      <section className="admin-welcome">
        <div className="admin-welcome-content">
          <span className="admin-welcome-label">
            <Icon name="shield" size={16} />
            CENTRE DE SUPERVISION
          </span>

          <h2>Tout DevOnDeck, en un seul endroit.</h2>

          <p>
            Retrouvez une vue globale de la plateforme et accédez rapidement aux outils
            d'administration.
          </p>

          <Link className="admin-welcome-link" to="/administrateur/comptes">
            Gérer les comptes
            <Icon name="arrow" size={17} />
          </Link>
        </div>

        <div className="admin-welcome-decoration" aria-hidden="true">
          <Icon name="shield" size={100} />
        </div>
      </section>

      {/* Indicateurs réels */}
      <section className="admin-stats-section">
        <div className="admin-section-heading">
          <div>
            <h2>Vue d'ensemble</h2>
            <p>Les indicateurs principaux de la plateforme</p>
          </div>

          <span className="admin-demo-note">
            {loading ? "Chargement..." : error ? "Données indisponibles" : "Données réelles"}
          </span>
        </div>

        {loading && (
          <p className="admin-statistics-note">Chargement des données de la plateforme...</p>
        )}

        {!loading && error && (
          <div className="admin-statistics-note" role="alert">
            <p>{error}</p>
            <button type="button" onClick={() => window.location.reload()}>
              Réessayer
            </button>
          </div>
        )}

        {!loading && !error && statistics && (
          <div className="admin-stats-grid">
            {stats.map((stat) => (
              <article className="admin-stat-card" key={stat.label}>
                <div className={`admin-stat-icon admin-stat-icon--${stat.tone}`}>
                  <Icon name={stat.icon} size={22} />
                </div>

                <div className="admin-stat-value">{stat.value}</div>

                <div className="admin-stat-label">{stat.label}</div>

                <div className="admin-stat-detail">{stat.detail}</div>
              </article>
            ))}
          </div>
        )}
      </section>

      {/* Accès rapide aux rubriques administratives */}
      <section className="admin-quick-section">
        <div className="admin-section-heading">
          <div>
            <h2>Administration</h2>
            <p>Accédez directement aux différentes rubriques</p>
          </div>
        </div>

        <div className="admin-quick-grid">
          {quickLinks.map((item) => (
            <Link className="admin-quick-card" to={item.to} key={item.to}>
              <span className="admin-quick-icon">
                <Icon name={item.icon} size={23} />
              </span>

              <span className="admin-quick-text">
                <strong>{item.title}</strong>
                <span>{item.description}</span>
              </span>

              <Icon name="arrow" size={19} />
            </Link>
          ))}
        </div>
      </section>

      {/* Activité récente : aucune donnée fictive n'est affichée. */}
      <section className="admin-activity-section">
        <div className="admin-section-heading">
          <div>
            <h2>Activité récente</h2>
            <p>Les dernières actions enregistrées sur la plateforme</p>
          </div>
        </div>

        <div className="admin-activity-list">
          <article className="admin-activity-item">
            <div className="admin-activity-icon">
              <Icon name="activity" size={19} />
            </div>

            <div className="admin-activity-copy">
              <strong>Historique des activités</strong>
              <p>
                L'affichage des événements récents sera disponible lorsqu'un historique d'activité
                sera connecté au backend.
              </p>
            </div>
          </article>
        </div>
      </section>
    </div>
  );
}
