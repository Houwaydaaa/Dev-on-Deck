import { Link } from "@tanstack/react-router";
import Icon from "../components/Icon";
import { useAuth } from "../context/AuthContext";
import { getHomePath } from "../utils/roles";

/** Route réservée : ne simule ni offres, ni candidatures, ni statistiques. */
export default function RubriqueEnAttente({ title, description }: { title: string; description: string }) {
  const { user } = useAuth();
  return (
    <div className="page">
      <div className="page-heading"><span className="eyebrow">DEVONDECK</span><h1>{title}</h1><p>{description}</p></div>
      <section className="waiting-panel">
        <div className="waiting-icon"><Icon name="briefcase" size={26} /></div>
        <h2>Votre espace se construit</h2>
        <p>Vous retrouverez bientôt les contenus et les actions de cette rubrique.</p>
        <Link className="button button--primary" to={getHomePath(user?.role) as "/"}>Retour au tableau de bord <Icon name="arrow" size={16} /></Link>
      </section>
    </div>
  );
}
