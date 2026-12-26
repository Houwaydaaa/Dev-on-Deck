import { createFileRoute } from "@tanstack/react-router";
import DeveloppeursPage from "@/features/organisation/pages/DeveloppeurDetailsPage";

// Page publique : liste des développeurs avec liens vers les profils publics.
export const Route = createFileRoute("/developpeurs")({
  component: () => <DeveloppeursPage publicMode />,
});