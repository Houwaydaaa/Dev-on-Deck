import { createFileRoute } from "@tanstack/react-router";
import RequireRole from "@/features/devondeck/components/RequireRole";
import DeveloppeurDetailsPage from "@/features/devondeck/developpeurs/DeveloppeurDetailsPage";
import { ROLES } from "@/features/devondeck/utils/roles";

export const Route = createFileRoute("/_app/organisation/developpeurs/$id")({
  component: () => {
    const { id } = Route.useParams();
    const identifiant = Number(id);

    if (!Number.isInteger(identifiant) || identifiant <= 0) {
      return <p>Identifiant de développeur invalide.</p>;
    }

    return (
      <RequireRole role={ROLES.ORGANISATION}>
        <DeveloppeurDetailsPage id={identifiant} />
      </RequireRole>
    );
  },
});
