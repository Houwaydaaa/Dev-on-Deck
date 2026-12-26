
import { useEffect, useState } from "react";
import { Link, Outlet, useLocation, useNavigate } from "@tanstack/react-router";
import { useAuth } from "../context/AuthContext";
import { getHomePath, ROLE_LABELS } from "../utils/roles";
import RoleMenu from "./RoleMenu";
import WorkspacePanels from "./WorkspacePanels";
import NotificationsBell from "./NotificationsBell";
import { Button } from "@/components/ui/button";
import Icon from "./Icon";
import logo from "@/assets/devondeck-logo.png";

/** Mise en page réutilisée par les trois espaces : sidebar desktop, hamburger mobile. */
export default function AppLayout() {
  const { user, signOut } = useAuth();
  const navigate = useNavigate();
  const [menuOpen, setMenuOpen] = useState(false);

  const pathname = useLocation({ select: (l) => l.pathname });

  // Fermer automatiquement le menu mobile lors d'un changement de page.
  useEffect(() => {
    setMenuOpen(false);
  }, [pathname]);

  // Permettre de fermer le menu mobile avec la touche Échap.
  useEffect(() => {
    if (!menuOpen) return;

    const onEscape = (event: KeyboardEvent) => {
      if (event.key === "Escape") setMenuOpen(false);
    };

    document.addEventListener("keydown", onEscape);

    return () => document.removeEventListener("keydown", onEscape);
  }, [menuOpen]);

  const roleLabel = user ? ROLE_LABELS[user.role] : "";
  const initials = (user?.displayName || user?.email || "D")
    .slice(0, 1)
    .toUpperCase();

  return (
    <WorkspacePanels>
      <div className="shell">
        <header className="topbar">
          <Button
            variant="ghost"
            className="mobile-menu-button"
            aria-label={menuOpen ? "Fermer le menu" : "Ouvrir le menu"}
            aria-controls="navigation-laterale"
            aria-expanded={menuOpen}
            onClick={() => setMenuOpen((v) => !v)}
          >
            <Icon name={menuOpen ? "close" : "menu"} size={23} />
          </Button>

          <div className="header-account">
            <div className="account-avatar" aria-hidden="true">
              {initials}
            </div>

            <div className="account-details">
              <strong>{user?.displayName || roleLabel}</strong>
              <span>{roleLabel}</span>
            </div>

            {/* Notifications pour le développeur et l'organisation. */}
            <NotificationsBell />

            {/* Déconnexion : retour à l'accueil public après suppression de la session. */}
            <button
              type="button"
              className="logout-button"
              onClick={async () => {
                await signOut();

                // L'utilisateur déconnecté revient sur la page d'accueil publique.
                await navigate({ to: "/" });
              }}
            >
              <Icon name="arrow" size={16} />
              <span>Déconnexion</span>
            </button>
          </div>
        </header>

        <div className="shell-grid">
          <div
            className={`sidebar-overlay${menuOpen ? " is-visible" : ""}`}
            onClick={() => setMenuOpen(false)}
            aria-hidden="true"
          />

          <aside
            id="navigation-laterale"
            className={`sidebar${menuOpen ? " is-open" : ""}`}
          >
            <div className="sidebar-inner">
              <Link
                className="sidebar-brand"
                to={getHomePath(user?.role) as "/"}
                aria-label="DevOnDeck — Accueil"
              >
                <img src={logo} alt="DevOnDeck" />
              </Link>

              <RoleMenu onNavigate={() => setMenuOpen(false)} />

              <div className="sidebar-foot">
                <span className="sidebar-dot" />
                Espace {roleLabel.toLowerCase()}
              </div>
            </div>
          </aside>

          <main id="contenu" className="content">
            <Outlet />
          </main>
        </div>
      </div>
    </WorkspacePanels>
  );
}
