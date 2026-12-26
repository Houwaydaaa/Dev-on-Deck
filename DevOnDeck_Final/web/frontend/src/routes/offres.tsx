
import { createFileRoute } from "@tanstack/react-router";
import OffresPage from "@/features/devondeck/offres/OffresPage";

// Route publique : permet aux visiteurs de consulter les offres.
export const Route = createFileRoute("/offres")({
  component: () => <OffresPage publicMode />,
});
