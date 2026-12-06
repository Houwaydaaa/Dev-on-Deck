import { createFileRoute, Navigate } from "@tanstack/react-router";
import { useAuth } from "@/features/devondeck/context/AuthContext";
import { getHomePath } from "@/features/devondeck/utils/roles";

export const Route = createFileRoute("/")({
  head: () => ({
    meta: [
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
      { title: "DevOnDeck — Espaces utilisateurs" },
      { name: "description", content: "DevOnDeck relie développeurs et organisations : chaque compte arrive dans son espace." },
      { property: "og:title", content: "DevOnDeck — Espaces utilisateurs" },
      { property: "og:description", content: "DevOnDeck relie développeurs et organisations : chaque compte arrive dans son espace." },
    ],
  }),
  component: HomeRedirect,
});

/** US-07-T03 : chaque compte arrive dans l'espace correspondant à son rôle. */
function HomeRedirect() {
  const { user, ready } = useAuth();
  if (!ready) return null;
  if (!user) return <Navigate to="/connexion" replace />;
  return <Navigate to={getHomePath(user.role) as "/"} replace />;
}
