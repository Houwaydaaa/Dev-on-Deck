import { Link } from "@tanstack/react-router";
import { useAuth } from "../context/AuthContext";
import { getHomePath } from "../utils/roles";
import Icon from "../components/Icon";

export default function AccesRefuse() {
  const { user } = useAuth();
  return (
    <main className="status-page">
      <div className="status-panel">
        <div className="status-icon">
          <Icon name="shield" size={26} />
        </div>
        <h1>Accès non autorisé</h1>
        <p>
          Cette page n’est pas accessible avec votre rôle. Si vous n’êtes pas connecté,
          connectez-vous pour accéder à votre espace.
        </p>
        {!user && (
          <Link className="button button--primary" to="/connexion">
            Se connecter <Icon name="arrow" size={17} />
          </Link>
        )}
        {user && (
          <Link className="button button--primary" to={getHomePath(user.role) as "/"}>
            Retour à mon espace <Icon name="arrow" size={17} />
          </Link>
        )}
      </div>
    </main>
  );
}
