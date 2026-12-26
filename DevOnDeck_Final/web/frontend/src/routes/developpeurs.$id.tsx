import { createFileRoute } from "@tanstack/react-router";
import RequireRole from "@/features/devondeck/components/RequireRole";
import DeveloppeurDetailsPage from "@/features/devondeck/developpeurs/DeveloppeurDetailsPage";
import { ROLES } from "@/features/devondeck/utils/roles";

// Route réservée à l'espace organisation.
export const Route = createFileRoute("/developpeurs/$id")({
  component: DeveloppeurDetailsRoute,
});

function DeveloppeurDetailsRoute() {
  // Récupérer l'identifiant du développeur depuis l'URL.
  const { id } = Route.useParams();
  const identifiant = Number(id);

  // Vérifier que l'identifiant est valide.
  if (!Number.isInteger(identifiant) || identifiant <= 0) {
    return <p>Identifiant de développeur invalide.</p>;
  }

  // Afficher le vrai composant de détail, uniquement pour une organisation.
  return (
    <RequireRole role={ROLES.ORGANISATION}>
      <DeveloppeurDetailsPage id={identifiant} />
    </RequireRole>
  );
}