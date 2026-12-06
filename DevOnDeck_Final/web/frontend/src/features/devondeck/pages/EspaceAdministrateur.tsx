import { useAuth } from "../context/AuthContext";
import RoleDashboard from "../components/RoleDashboard";

/** US-07-T02 : accueil administrateur. */
export default function EspaceAdministrateur() {
  const { user } = useAuth();
  return <RoleDashboard
    eyebrow="ESPACE ADMINISTRATEUR" title="Bienvenue" firstName={user?.displayName || ''}
    subtitle="Une vue d'ensemble sur les espaces et les activités de la plateforme."
    icon="shield" heroTitle="Supervisez DevOnDeck"
    heroDescription="Retrouvez les rubriques de gestion des comptes, des offres et des indicateurs d’activité."
    cards={[
      { title: 'Gestion des comptes', description: 'Accédez à la rubrique de gestion des utilisateurs.', to: '/administrateur/comptes', icon: 'users' },
      { title: 'Gestion des offres', description: 'Accédez à la rubrique de gestion des annonces.', to: '/administrateur/offres', icon: 'briefcase' },
      { title: 'Statistiques', description: 'Consultez l’espace prévu pour les indicateurs de la plateforme.', to: '/administrateur/statistiques', icon: 'chart' },
    ]}
  />;
}
