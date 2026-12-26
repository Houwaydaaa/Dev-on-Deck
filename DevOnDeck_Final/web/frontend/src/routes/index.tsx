import { createFileRoute, Navigate } from "@tanstack/react-router";
import { useAuth } from "@/features/devondeck/context/AuthContext";
import { getHomePath } from "@/features/devondeck/utils/roles";
import PublicHomePage from "@/features/devondeck/pages/PublicHomePage";

export const Route = createFileRoute("/")({
  head: () => ({
    meta: [
      { title: "DevOnDeck — La plateforme de recrutement tech" },
      {
        name: "description",
        content:
          "Découvrez des offres d'emploi et des profils de développeurs sur DevOnDeck.",
      },
      { property: "og:type", content: "website" },
      { property: "og:title", content: "DevOnDeck — La plateforme de recrutement tech" },
      {
        property: "og:description",
        content: "Connectez les développeurs aux organisations.",
      },
    ],
  }),
  component: HomeRedirect,
});

function HomeRedirect() {
  const { user, ready } = useAuth();

  // Attendre la vérification de la session avant d'afficher la page.
  if (!ready) return null;

  // Un visiteur non connecté voit la page publique.
  if (!user) return <PublicHomePage />;

  // Un utilisateur connecté rejoint l'espace correspondant à son rôle.
  return <Navigate to={getHomePath(user.role) as "/"} replace />;
}