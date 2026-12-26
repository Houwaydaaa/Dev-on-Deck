import { useEffect, useMemo, useState } from "react";
import Icon from "../../devondeck/components/Icon";

import { API_BASE_URL, authHeaders, readJson, readErrorMessage } from "../../devondeck/services/api";

// ============================================================
// 1. TYPES UTILISES PAR LA PAGE
// ============================================================

// Les rôles autorisés dans la gestion des comptes.
type AccountRole = "DEVELOPPEUR" | "ORGANISATION";

// Les statuts affichés dans l'interface.
type AccountStatus = "Actif" | "Suspendu";

// Structure utilisée par le frontend.
type Account = {
  id: number;
  name: string;
  email: string;
  role: AccountRole;
  status: AccountStatus;
  joinedAt: string;
  location: string;
};

// Structure exacte renvoyée par CompteAdministrateurResponse
// dans le backend Spring Boot.
type AccountApiResponse = {
  id: number;
  name: string;
  email: string;
  role: AccountRole;
  status: "ACTIF" | "SUSPENDU";
  joinedAt: string;
  location: string;
};

// Structure de la réponse du PATCH.
type UpdateStatusResponse = {
  message: string;
  account: AccountApiResponse;
};

// ============================================================
// 2. CONVERSION DES DONNEES DU BACKEND
// ============================================================

// Convertit le format ACTIF/SUSPENDU en Actif/Suspendu
// pour conserver les textes et les classes CSS actuels.
function convertAccount(data: AccountApiResponse): Account {
  return {
    id: data.id,
    name: data.name,
    email: data.email,
    role: data.role,
    status: data.status === "SUSPENDU" ? "Suspendu" : "Actif",
    joinedAt: formatDate(data.joinedAt),
    location: data.location || "Non renseignée",
  };
}

// Convertit la date reçue du backend en format JJ/MM/AAAA.
function formatDate(value: string): string {
  if (!value) return "Non renseignée";

  const date = new Date(value);

  if (Number.isNaN(date.getTime())) {
    return value;
  }

  return new Intl.DateTimeFormat("fr-FR").format(date);
}

// ============================================================
// 3. PAGE GESTION DES COMPTES
// ============================================================

export default function GestionComptesAdministrateur() {
  // Les comptes seront chargés depuis PostgreSQL.
  const [accounts, setAccounts] = useState<Account[]>([]);

  // Etats de recherche et de filtrage.
  const [search, setSearch] = useState("");
  const [roleFilter, setRoleFilter] = useState("TOUS");
  const [statusFilter, setStatusFilter] = useState("TOUS");

  // Compte actuellement affiché dans la fenêtre de détails.
  const [selectedAccount, setSelectedAccount] = useState<Account | null>(null);

  // Etats de chargement et de gestion des erreurs.
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [updatingId, setUpdatingId] = useState<number | null>(null);

  // ----------------------------------------------------------
  // 4. RECUPERATION DES COMPTES DEPUIS LE BACKEND
  // ----------------------------------------------------------

  async function loadAccounts() {
    try {
      setLoading(true);
      setError("");

      const response = await fetch(`${API_BASE_URL}/api/admin/comptes`, {
        method: "GET",
        headers: {
          ...authHeaders(),
          Accept: "application/json",
        },
      });

      // Le backend peut renvoyer un message en cas d'erreur.
      if (!response.ok) {
        const message = await readErrorMessage(response, "Impossible de récupérer les comptes.");

        throw new Error(
          response.status === 401
            ? "Session expirée ou utilisateur non authentifié. Reconnectez-vous."
            : response.status === 403
              ? "Accès refusé : un compte administrateur est nécessaire."
              : message,
        );
      }

      const data = await readJson<AccountApiResponse[]>(response);

      if (!Array.isArray(data)) {
        throw new Error("Format de réponse du serveur invalide.");
      }

      // Conversion des comptes reçus du backend.
      const convertedAccounts = data.map(convertAccount);

      setAccounts(convertedAccounts);

      // Si la fenêtre de détails est ouverte, on actualise
      // également le compte sélectionné.
      setSelectedAccount((current) => {
        if (!current) return null;

        return convertedAccounts.find((account) => account.id === current.id) ?? null;
      });
    } catch (err) {
      console.error("Erreur chargement comptes :", err);

      setError(
        err instanceof Error ? err.message : "Une erreur est survenue pendant le chargement.",
      );
    } finally {
      setLoading(false);
    }
  }

  // Chargement automatique au premier affichage de la page.
  useEffect(() => {
    void loadAccounts();
  }, []);

  // ----------------------------------------------------------
  // 5. STATISTIQUES DES COMPTES
  // ----------------------------------------------------------

  const activeCount = accounts.filter((account) => account.status === "Actif").length;

  const suspendedCount = accounts.filter((account) => account.status === "Suspendu").length;

  const developerCount = accounts.filter((account) => account.role === "DEVELOPPEUR").length;

  const organisationCount = accounts.filter((account) => account.role === "ORGANISATION").length;

  // ----------------------------------------------------------
  // 6. RECHERCHE ET FILTRES
  // ----------------------------------------------------------

  const filteredAccounts = useMemo(() => {
    const normalizedSearch = search.trim().toLowerCase();

    return accounts.filter((account) => {
      const matchesSearch =
        account.name.toLowerCase().includes(normalizedSearch) ||
        account.email.toLowerCase().includes(normalizedSearch);

      const matchesRole = roleFilter === "TOUS" || account.role === roleFilter;

      const matchesStatus = statusFilter === "TOUS" || account.status === statusFilter;

      return matchesSearch && matchesRole && matchesStatus;
    });
  }, [accounts, search, roleFilter, statusFilter]);

  // ----------------------------------------------------------
  // 7. ACTIVATION / SUSPENSION AVEC ENREGISTREMENT POSTGRESQL
  // ----------------------------------------------------------

  async function toggleStatus(id: number) {
    // Evite plusieurs modifications simultanées du même compte.
    if (updatingId !== null) return;

    const account = accounts.find((item) => item.id === id);

    if (!account) return;

    // Le statut demandé au backend.
    const newStatus = account.status === "Actif" ? "SUSPENDU" : "ACTIF";

    try {
      setUpdatingId(id);
      setError("");

      // Appel PATCH vers l'API AdministrationController.
      const response = await fetch(`${API_BASE_URL}/api/admin/comptes/${id}/statut`, {
        method: "PATCH",
        headers: {
          ...authHeaders(),
          "Content-Type": "application/json",
          Accept: "application/json",
        },
        body: JSON.stringify({
          status: newStatus,
        }),
      });

      if (!response.ok) {
        const message = await readErrorMessage(
          response,
          "Impossible de modifier le statut du compte.",
        );

        throw new Error(
          response.status === 401
            ? "Session expirée. Reconnectez-vous."
            : response.status === 403
              ? "Vous n'avez pas les droits nécessaires."
              : message,
        );
      }

      const data = await readJson<UpdateStatusResponse>(response);

      if (!data?.account) {
        throw new Error("Réponse du serveur invalide.");
      }

      // On utilise le compte réellement renvoyé par le backend,
      // et non une simple modification locale.
      const updatedAccount = convertAccount(data.account);

      setAccounts((current) => current.map((item) => (item.id === id ? updatedAccount : item)));

      // Synchronisation de la fenêtre de détails si elle est ouverte.
      setSelectedAccount((current) => (current?.id === id ? updatedAccount : current));
    } catch (err) {
      console.error("Erreur modification statut :", err);

      setError(err instanceof Error ? err.message : "Impossible de modifier le statut.");
    } finally {
      setUpdatingId(null);
    }
  }

  // ============================================================
  // 8. AFFICHAGE DE LA PAGE
  // ============================================================

  return (
    <main className="admin-accounts-page">
      {/* En-tête de la page */}
      <header className="admin-accounts-heading">
        <div>
          <span className="admin-accounts-eyebrow">ADMINISTRATION</span>

          <h1>Gestion des comptes</h1>

          <p>Consultez et gérez les comptes des développeurs et des organisations.</p>
        </div>

        <div className="admin-accounts-total">
          <Icon name="users" size={19} />
          <span>{accounts.length} comptes au total</span>
        </div>
      </header>

      {/* Affichage des éventuelles erreurs */}
      {error && (
        <div
          role="alert"
          style={{
            padding: "12px 16px",
            marginBottom: "18px",
            borderRadius: "8px",
            background: "#fff0f0",
            color: "#a12626",
          }}
        >
          {error}
        </div>
      )}

      {/* Cartes statistiques */}
      <section className="admin-accounts-stats" aria-label="Statistiques des comptes">
        <article className="admin-account-stat">
          <div className="admin-account-stat-icon violet">
            <Icon name="users" size={21} />
          </div>

          <div>
            <strong>{loading ? "..." : accounts.length}</strong>
            <span>Total des comptes</span>
          </div>
        </article>

        <article className="admin-account-stat">
          <div className="admin-account-stat-icon green">
            <Icon name="check" size={21} />
          </div>

          <div>
            <strong>{loading ? "..." : activeCount}</strong>
            <span>Comptes actifs</span>
          </div>
        </article>

        <article className="admin-account-stat">
          <div className="admin-account-stat-icon rose">
            <Icon name="lock" size={21} />
          </div>

          <div>
            <strong>{loading ? "..." : suspendedCount}</strong>
            <span>Comptes suspendus</span>
          </div>
        </article>

        <article className="admin-account-stat">
          <div className="admin-account-stat-icon peach">
            <Icon name="building" size={21} />
          </div>

          <div>
            <strong>{loading ? "..." : `${developerCount} / ${organisationCount}`}</strong>

            <span>Développeurs / Organisations</span>
          </div>
        </article>
      </section>

      {/* Tableau de gestion des comptes */}
      <section className="admin-accounts-panel">
        <div className="admin-accounts-panel-heading">
          <div>
            <h2>Liste des comptes</h2>
            <p>Recherchez un compte ou filtrez les résultats.</p>
          </div>

          <span className="admin-accounts-result-count">{filteredAccounts.length} résultat(s)</span>
        </div>

        {/* Recherche et filtres */}
        <div className="admin-accounts-filters">
          <label className="admin-accounts-search">
            <Icon name="search" size={19} />

            <input
              type="search"
              placeholder="Rechercher par nom ou email..."
              value={search}
              onChange={(event) => setSearch(event.target.value)}
            />
          </label>

          <label className="admin-accounts-select">
            <span>Type de compte</span>

            <select value={roleFilter} onChange={(event) => setRoleFilter(event.target.value)}>
              <option value="TOUS">Tous les types</option>
              <option value="DEVELOPPEUR">Développeurs</option>
              <option value="ORGANISATION">Organisations</option>
            </select>
          </label>

          <label className="admin-accounts-select">
            <span>Statut</span>

            <select value={statusFilter} onChange={(event) => setStatusFilter(event.target.value)}>
              <option value="TOUS">Tous les statuts</option>
              <option value="Actif">Actifs</option>
              <option value="Suspendu">Suspendus</option>
            </select>
          </label>
        </div>

        {/* Tableau */}
        <div className="admin-accounts-table-wrap">
          <table className="admin-accounts-table">
            <thead>
              <tr>
                <th>Compte</th>
                <th>Type</th>
                <th>Localisation</th>
                <th>Date d'inscription</th>
                <th>Statut</th>
                <th className="admin-accounts-actions-heading">Actions</th>
              </tr>
            </thead>

            <tbody>
              {/* Chargement des comptes */}
              {loading && (
                <tr>
                  <td colSpan={6}>
                    <div className="admin-accounts-empty">Chargement des comptes...</div>
                  </td>
                </tr>
              )}

              {/* Comptes reçus depuis PostgreSQL */}
              {!loading &&
                filteredAccounts.map((account) => (
                  <tr key={account.id}>
                    <td>
                      <div className="admin-account-identity">
                        <div
                          className={`admin-account-avatar ${
                            account.role === "ORGANISATION" ? "organisation" : ""
                          }`}
                        >
                          <Icon
                            name={account.role === "ORGANISATION" ? "building" : "user"}
                            size={18}
                          />
                        </div>

                        <div>
                          <strong>{account.name}</strong>
                          <span>{account.email}</span>
                        </div>
                      </div>
                    </td>

                    <td>
                      <span
                        className={`admin-account-role ${
                          account.role === "ORGANISATION" ? "organisation" : ""
                        }`}
                      >
                        {account.role === "DEVELOPPEUR" ? "Développeur" : "Organisation"}
                      </span>
                    </td>

                    <td>{account.location}</td>

                    <td>{account.joinedAt}</td>

                    <td>
                      <span
                        className={`admin-account-status ${
                          account.status === "Actif" ? "active" : "suspended"
                        }`}
                      >
                        <span />
                        {account.status}
                      </span>
                    </td>

                    <td>
                      <div className="admin-account-actions">
                        <button
                          type="button"
                          className="admin-account-view"
                          onClick={() => setSelectedAccount(account)}
                        >
                          Voir
                        </button>

                        <button
                          type="button"
                          disabled={updatingId === account.id}
                          className={`admin-account-toggle ${
                            account.status === "Actif" ? "suspend" : "activate"
                          }`}
                          onClick={() => void toggleStatus(account.id)}
                        >
                          {updatingId === account.id
                            ? "Patientez..."
                            : account.status === "Actif"
                              ? "Suspendre"
                              : "Activer"}
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}

              {/* Aucun compte correspondant aux filtres */}
              {!loading && !error && filteredAccounts.length === 0 && (
                <tr>
                  <td colSpan={6}>
                    <div className="admin-accounts-empty">
                      <Icon name="search" size={28} />

                      <strong>Aucun compte trouvé</strong>

                      <span>Essayez de modifier votre recherche ou vos filtres.</span>
                    </div>
                  </td>
                </tr>
              )}

              {/* Erreur de chargement */}
              {!loading && error && accounts.length === 0 && (
                <tr>
                  <td colSpan={6}>
                    <div className="admin-accounts-empty">Impossible de charger les comptes.</div>
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      </section>

      {/* Fenêtre de détails du compte */}
      {selectedAccount && (
        <div className="admin-account-modal-backdrop" onClick={() => setSelectedAccount(null)}>
          <section
            className="admin-account-modal"
            role="dialog"
            aria-modal="true"
            aria-labelledby="admin-account-modal-title"
            onClick={(event) => event.stopPropagation()}
          >
            <button
              type="button"
              className="admin-account-modal-close"
              onClick={() => setSelectedAccount(null)}
              aria-label="Fermer"
            >
              <Icon name="close" size={20} />
            </button>

            <div className="admin-account-modal-icon">
              <Icon
                name={selectedAccount.role === "ORGANISATION" ? "building" : "user"}
                size={27}
              />
            </div>

            <span className="admin-accounts-eyebrow">DÉTAILS DU COMPTE</span>

            <h2 id="admin-account-modal-title">{selectedAccount.name}</h2>

            <p className="admin-account-modal-email">{selectedAccount.email}</p>

            <div className="admin-account-details">
              <div>
                <span>Type de compte</span>

                <strong>
                  {selectedAccount.role === "DEVELOPPEUR" ? "Développeur" : "Organisation"}
                </strong>
              </div>

              <div>
                <span>Localisation</span>
                <strong>{selectedAccount.location}</strong>
              </div>

              <div>
                <span>Date d'inscription</span>
                <strong>{selectedAccount.joinedAt}</strong>
              </div>

              <div>
                <span>Statut</span>
                <strong>{selectedAccount.status}</strong>
              </div>
            </div>

            <button
              type="button"
              disabled={updatingId === selectedAccount.id}
              className={`admin-account-modal-action ${
                selectedAccount.status === "Actif" ? "suspend" : "activate"
              }`}
              onClick={() => void toggleStatus(selectedAccount.id)}
            >
              {updatingId === selectedAccount.id
                ? "Patientez..."
                : selectedAccount.status === "Actif"
                  ? "Suspendre ce compte"
                  : "Activer ce compte"}
            </button>
          </section>
        </div>
      )}
    </main>
  );
}
