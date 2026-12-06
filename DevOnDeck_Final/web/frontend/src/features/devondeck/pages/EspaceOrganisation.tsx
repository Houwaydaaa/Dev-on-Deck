import { useAuth } from "../context/AuthContext";
import RoleDashboard from "../components/RoleDashboard";

/** US-07-T02 : accueil de l'organisation. */
export default function EspaceOrganisation() {
  const { user } = useAuth();
  return <RoleDashboard
    eyebrow="ESPACE ORGANISATION" title="Bienvenue" firstName={user?.displayName || ''}
    subtitle="Pilotez vos recrutements depuis un espace clair et centralisé."
    icon="building" heroTitle="Recrutez les talents de demain"
    heroDescription="Publiez vos besoins, consultez vos offres et retrouvez les candidatures de vos futurs collaborateurs."
    cards={[
      { title: 'Publier une offre', description: 'Accédez à l’espace de publication des offres.', to: '/organisation/offres/nouvelle', icon: 'plus' },
      { title: 'Mes offres', description: 'Retrouvez les annonces publiées par votre organisation.', to: '/organisation/offres', icon: 'briefcase' },
      { title: 'Candidatures reçues', description: 'Accédez aux candidatures associées à vos offres.', to: '/organisation/candidatures', icon: 'clipboard' },
      { title: 'Rechercher des développeurs', description: 'Accédez à la recherche de profils selon les compétences.', to: '/organisation/developpeurs', icon: 'users' },
    ]}
  />;
}
