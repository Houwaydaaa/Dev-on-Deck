import { createFileRoute } from "@tanstack/react-router";
import RequireRole from "@/features/devondeck/components/RequireRole";
import GestionComptesAdministrateur from "@/features/administrateur/pages/GestionComptesAdministrateur";
import { ROLES } from "@/features/devondeck/utils/roles";

function AdministrateurComptesPage() {
  return (
    <RequireRole role={ROLES.ADMINISTRATEUR}>
      <GestionComptesAdministrateur />
    </RequireRole>
  );
}

export const Route = createFileRoute("/_app/administrateur/comptes")({
  component: AdministrateurComptesPage,
});
