import { Link } from "@tanstack/react-router";

export default function PageIntrouvable() {
  return (
    <main className="status-page">
      <div className="status-panel">
        <span className="status-code">404</span>
        <h1>Page introuvable</h1>
        <p>Cette adresse n'existe pas ou n'est plus disponible.</p>
        <Link to="/" className="button button--primary">Retour à l'accueil →</Link>
      </div>
    </main>
  );
}
