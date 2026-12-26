import { useEffect, useMemo, useState } from "react";
import { API_BASE_URL, authHeaders } from "../../devondeck/services/api";

/**
 * Structure des statistiques reçues depuis le backend Spring Boot.
 * Ces noms correspondent exactement au DTO StatistiquesAdministrateurResponse.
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

const userColors = ["#7B2D8E", "#C0394F", "#FF9E8A"];
const offerColors = ["#269B72", "#C0394F"];

export default function StatistiquesAdministrateur() {
  // Période sélectionnée pour le graphique : 3 ou 6 mois.
  const [period, setPeriod] = useState("6");

  // Données reçues du backend.
  const [statistics, setStatistics] = useState<StatistiquesAdministrateur | null>(null);

  // États de chargement et de gestion des erreurs.
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  /**
   * Chargement des statistiques depuis PostgreSQL via l'API.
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
          const message = await response.text();

          throw new Error(message || `Erreur HTTP ${response.status}`);
        }

        const data: StatistiquesAdministrateur = await response.json();

        if (!cancelled) {
          setStatistics(data);
        }
      } catch (err) {
        if (!cancelled) {
          setError(err instanceof Error ? err.message : "Impossible de charger les statistiques.");
        }
      } finally {
        if (!cancelled) {
          setLoading(false);
        }
      }
    }

    chargerStatistiques();

    // Évite de modifier l'état si le composant est démonté.
    return () => {
      cancelled = true;
    };
  }, []);

  // Sélectionner les 3 ou 6 derniers mois.
  const displayedMonthlyData = useMemo(() => {
    if (!statistics) return [];

    return statistics.monthlyRegistrations.slice(-Number(period));
  }, [statistics, period]);

  // Valeur maximale utilisée pour dimensionner les barres.
  const maxUsers = Math.max(...displayedMonthlyData.map((item) => item.users), 1);

  // Répartition réelle des comptes par rôle.
  const userDistribution = statistics
    ? [
        {
          label: "Développeurs",
          value: statistics.developers,
          color: userColors[0],
        },
        {
          label: "Organisations",
          value: statistics.organizations,
          color: userColors[1],
        },
        {
          label: "Administrateurs",
          value: statistics.administrators,
          color: userColors[2],
        },
      ]
    : [];

  // Répartition réelle des offres.
  const offerDistribution = statistics
    ? [
        {
          label: "Publiées",
          value: statistics.publishedOffers,
          color: offerColors[0],
        },
        {
          label: "Suspendues",
          value: statistics.suspendedOffers,
          color: offerColors[1],
        },
      ]
    : [];

  // Indicateurs principaux calculés depuis la base de données.
  const kpis = statistics
    ? [
        {
          label: "Utilisateurs",
          value: statistics.totalUsers,
          detail: `${statistics.developers} développeurs`,
        },
        {
          label: "Organisations",
          value: statistics.organizations,
          detail: "Comptes organisations",
        },
        {
          label: "Offres publiées",
          value: statistics.publishedOffers,
          detail: `Sur ${statistics.totalOffers} offres`,
        },
        {
          label: "Candidatures",
          value: statistics.totalApplications,
          detail: `${statistics.suspendedOffers} offres suspendues`,
        },
      ]
    : [];

  return (
    <main className="admin-statistics-page">
      {/* En-tête de la page */}
      <header className="page-heading">
        <span className="eyebrow">ESPACE ADMINISTRATEUR</span>
        <h1>Statistiques</h1>
        <p>Suivez l'activité et l'évolution de la plateforme DevOnDeck.</p>
      </header>

      {/* Message de chargement */}
      {loading && (
        <p className="admin-statistics-note">
          Chargement des statistiques depuis la base de données...
        </p>
      )}

      {/* Message d'erreur */}
      {!loading && error && (
        <section className="admin-statistics-panel">
          <p role="alert">Impossible de charger les statistiques : {error}</p>
          <button type="button" onClick={() => window.location.reload()}>
            Réessayer
          </button>
        </section>
      )}

      {/* Afficher les statistiques uniquement après le chargement. */}
      {!loading && !error && statistics && (
        <>
          {/* Indicateurs clés */}
          <section className="admin-statistics-kpis">
            {kpis.map((statistic) => (
              <article className="admin-stat-card" key={statistic.label}>
                <span className="admin-stat-label">{statistic.label}</span>
                <strong>{statistic.value}</strong>
                <span className="admin-stat-detail">{statistic.detail}</span>
              </article>
            ))}
          </section>

          {/* Graphique des inscriptions mensuelles */}
          <section className="admin-statistics-panel">
            <div className="admin-panel-heading">
              <div>
                <h2>Évolution de la plateforme</h2>
                <p>Nombre de nouvelles inscriptions par mois.</p>
              </div>

              <select
                value={period}
                onChange={(event) => setPeriod(event.target.value)}
                aria-label="Période du graphique"
              >
                <option value="3">3 derniers mois</option>
                <option value="6">6 derniers mois</option>
              </select>
            </div>

            <div className="admin-statistics-chart">
              <div className="admin-chart-y-labels">
                <span>{maxUsers}</span>
                <span>{Math.round(maxUsers * 0.8)}</span>
                <span>{Math.round(maxUsers * 0.6)}</span>
                <span>{Math.round(maxUsers * 0.4)}</span>
                <span>{Math.round(maxUsers * 0.2)}</span>
                <span>0</span>
              </div>

              <div className="admin-chart-bars">
                {displayedMonthlyData.map((item, index) => (
                  <div className="admin-chart-column" key={`${item.month}-${index}`}>
                    <div className="admin-chart-bar-group">
                      <div
                        className="admin-chart-bar"
                        style={{
                          height: `${(item.users / maxUsers) * 100}%`,
                        }}
                        title={`${item.users} inscriptions`}
                      />
                    </div>

                    <span className="admin-chart-month">{item.month}</span>
                    <span className="admin-chart-value">{item.users}</span>
                  </div>
                ))}
              </div>
            </div>

            <div className="admin-chart-legend">
              <span>
                <i className="admin-legend-dot admin-legend-dot--users" />
                Nouvelles inscriptions
              </span>
            </div>
          </section>

          {/* Répartition des utilisateurs et des offres */}
          <div className="admin-statistics-grid">
            <section className="admin-statistics-panel">
              <div className="admin-panel-heading">
                <div>
                  <h2>Répartition des utilisateurs</h2>
                  <p>Comptes enregistrés selon leur rôle.</p>
                </div>
              </div>

              <div className="admin-distribution-total">
                <strong>{statistics.totalUsers}</strong>
                <span>Comptes</span>
              </div>

              <div className="admin-distribution-list">
                {userDistribution.map((item) => {
                  const percentage =
                    statistics.totalUsers > 0 ? (item.value / statistics.totalUsers) * 100 : 0;

                  return (
                    <div className="admin-distribution-item" key={item.label}>
                      <div className="admin-distribution-heading">
                        <span>
                          <i className="admin-legend-dot" style={{ backgroundColor: item.color }} />
                          {item.label}
                        </span>
                        <strong>
                          {item.value} ({Math.round(percentage)} %)
                        </strong>
                      </div>

                      <div className="admin-distribution-track">
                        <div
                          className="admin-distribution-fill"
                          style={{
                            width: `${percentage}%`,
                            backgroundColor: item.color,
                          }}
                        />
                      </div>
                    </div>
                  );
                })}
              </div>
            </section>

            <section className="admin-statistics-panel">
              <div className="admin-panel-heading">
                <div>
                  <h2>État des offres</h2>
                  <p>Répartition des offres par statut.</p>
                </div>
              </div>

              <div className="admin-distribution-total">
                <strong>{statistics.totalOffers}</strong>
                <span>Offres</span>
              </div>

              <div className="admin-distribution-list">
                {offerDistribution.map((item) => {
                  const percentage =
                    statistics.totalOffers > 0 ? (item.value / statistics.totalOffers) * 100 : 0;

                  return (
                    <div className="admin-distribution-item" key={item.label}>
                      <div className="admin-distribution-heading">
                        <span>
                          <i className="admin-legend-dot" style={{ backgroundColor: item.color }} />
                          {item.label}
                        </span>
                        <strong>
                          {item.value} ({Math.round(percentage)} %)
                        </strong>
                      </div>

                      <div className="admin-distribution-track">
                        <div
                          className="admin-distribution-fill"
                          style={{
                            width: `${percentage}%`,
                            backgroundColor: item.color,
                          }}
                        />
                      </div>
                    </div>
                  );
                })}
              </div>
            </section>
          </div>

          {/* Indication que les données proviennent du backend. */}
          <p className="admin-statistics-note">
            Statistiques actualisées à partir des données réelles de la base de données DevOnDeck.
          </p>
        </>
      )}
    </main>
  );
}
