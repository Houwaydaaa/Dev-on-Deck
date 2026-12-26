import { createFileRoute } from "@tanstack/react-router";
import RequireRole from "@/features/devondeck/components/RequireRole";
import DeveloppeurDetailsPage from "@/features/devondeck/developpeurs/DeveloppeurDetailsPage";
import { ROLES } from "@/features/devondeck/utils/roles";

export const Route = createFileRoute("/_app/developpeur/offres/$id")({
  // Composant de la page : le nom commence par une majuscule
  // pour respecter les règles des composants React et des Hooks.
  component: DeveloppeurDetailsRoute,
});

function DeveloppeurDetailsRoute() {
  // Récupération de l'identifiant du développeur depuis l'URL.
  const { id } = Route.useParams();
  const identifiant = Number(id);

  // Vérification de la validité de l'identifiant.
  if (!Number.isInteger(identifiant) || identifiant <= 0) {
    return <p>Identifiant de développeur invalide.</p>;
  }

  // La page est accessible uniquement aux organisations.
  return (
    <RequireRole role={ROLES.ORGANISATION}>
      <DeveloppeurDetailsPage id={identifiant} />
    </RequireRole>
  );
}
