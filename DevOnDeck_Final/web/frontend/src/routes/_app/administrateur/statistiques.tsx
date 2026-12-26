import { createFileRoute } from "@tanstack/react-router";

// Protection de l'espace administrateur.
import RequireRole from "@/features/devondeck/components/RequireRole";

// Composant qui affiche les statistiques de la plateforme.
import StatistiquesAdministrateur from "@/features/administrateur/pages/StatistiquesAdministrateur";

// Rôle autorisé à consulter cette page.
import { ROLES } from "@/features/devondeck/utils/roles";

/**
 * ============================================================
 * ROUTE : STATISTIQUES ADMINISTRATEUR
 * ============================================================
 *
 * Cette page permet à l'administrateur de consulter :
 * - les indicateurs généraux de la plateforme ;
 * - l'évolution de l'activité ;
 * - la répartition des utilisateurs ;
 * - les statistiques des offres ;
 * - les activités récentes.
 */

// Définition de la route.
export const Route = createFileRoute("/_app/administrateur/statistiques")({
  // Métadonnées de la page.
  head: () => ({
    meta: [
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
      { title: "Statistiques — DevOnDeck" },
      {
        name: "description",
        content: "Consulter les statistiques et les indicateurs d'activité de DevOnDeck.",
      },
      {
        property: "og:title",
        content: "Statistiques — DevOnDeck",
      },
      {
        property: "og:description",
        content: "Tableau de bord des statistiques de la plateforme DevOnDeck.",
      },
    ],
  }),

  // Vérification du rôle avant d'afficher les statistiques.
  component: AdministrateurStatistiquesPage,
});

// Composant de la page.
function AdministrateurStatistiquesPage() {
  return (
    <RequireRole role={ROLES.ADMINISTRATEUR}>
      <StatistiquesAdministrateur />
    </RequireRole>
  );
}
