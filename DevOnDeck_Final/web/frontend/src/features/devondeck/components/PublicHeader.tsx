
import { Link } from "@tanstack/react-router";
import "./PublicHeader.css";

/**
 * En-tête public de DevOnDeck.
 * Le bouton principal dirige les visiteurs vers la création de compte.
 */
export default function PublicHeader() {
  return (
    <header className="public-header">
      <div className="public-header__inner">

        {/* Bouton de retour vers la page d'accueil */}
        <Link
          to="/"
          className="public-header__home"
          aria-label="Retour à l'accueil"
          title="Accueil"
        >
          <svg
            viewBox="0 0 24 24"
            width="23"
            height="23"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
            aria-hidden="true"
          >
            <path d="m3 10 9-7 9 7" />
            <path d="M5 9v12h14V9" />
            <path d="M9 21v-7h6v7" />
          </svg>
        </Link>

        {/* Bouton d'inscription */}
        <Link
          to="/inscription"
          className="public-header__join"
        >
          Rejoindre la plateforme
          <span aria-hidden="true"> →</span>
        </Link>

      </div>
    </header>
  );
}
