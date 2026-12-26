import { createFileRoute } from "@tanstack/react-router";
import RequireRole from "@/features/devondeck/components/RequireRole";
import MatchingPage from "@/features/organisation/matching/MatchingPage";
import { ROLES } from "@/features/devondeck/utils/roles";

export const Route = createFileRoute("/_app/organisation/matching")({
  head: () => ({
    meta: [
      { title: "Matching profils et offres — DevOnDeck" },
      {
        name: "description",
        content: "Classez les développeurs selon leur correspondance avec une de vos offres.",
      },
    ],
  }),
  component: () => (
    <RequireRole role={ROLES.ORGANISATION}>
      <MatchingPage />
    </RequireRole>
  ),
});

