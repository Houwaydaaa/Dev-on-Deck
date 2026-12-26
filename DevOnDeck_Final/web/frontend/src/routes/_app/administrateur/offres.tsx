import { createFileRoute } from "@tanstack/react-router";

// Protection de la page : seul un administrateur peut y accéder.
import RequireRole from "@/features/devondeck/components/RequireRole";

// Nouveau composant de gestion des offres.
import GestionOffresAdministrateur from "@/features/administrateur/pages/GestionOffresAdministrateur";

// Récupération du rôle administrateur.
import { ROLES } from "@/features/devondeck/utils/roles";

/**
 * ============================================================
 * ROUTE : GESTION DES OFFRES ADMINISTRATEUR
 * ============================================================
 *
 * Cette route affiche la page permettant à l'administrateur de :
 * - consulter les offres ;
 * - rechercher et filtrer les offres ;
 * - publier ou refuser une offre ;
 * - consulter les détails ;
 * - supprimer une offre.
 *
 * Le composant de gestion contient la logique et l'affichage.
 * RequireRole protège l'accès à cette page.
 */

// Composant principal de la route.
function AdministrateurOffresPage() {
  return (
    <RequireRole role={ROLES.ADMINISTRATEUR}>
      <GestionOffresAdministrateur />
    </RequireRole>
  );
}

// Déclaration de la route TanStack Router.
export const Route = createFileRoute("/_app/administrateur/offres")({
  // Informations affichées dans les métadonnées de la page.
  head: () => ({
    meta: [
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
      { title: "Gestion des offres — DevOnDeck" },
      {
        name: "description",
        content: "Consulter, filtrer et superviser les offres de DevOnDeck.",
      },
      {
        property: "og:title",
        content: "Gestion des offres — DevOnDeck",
      },
      {
        property: "og:description",
        content: "Espace administrateur dédié à la supervision des offres.",
      },
    ],
  }),

  // Composant affiché lorsque l'utilisateur ouvre cette route.
  component: AdministrateurOffresPage,
});
