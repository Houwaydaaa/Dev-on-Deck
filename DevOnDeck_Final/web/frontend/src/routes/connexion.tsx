import { createFileRoute } from "@tanstack/react-router";
import Connexion from "@/features/devondeck/auth/Connexion";

export const Route = createFileRoute("/connexion")({
  head: () => ({
    meta: [
      { title: "Connexion — DevOnDeck" },
      { name: "description", content: "Connectez-vous à votre espace DevOnDeck." },
      { property: "og:title", content: "Connexion — DevOnDeck" },
      { property: "og:description", content: "Connectez-vous à votre espace DevOnDeck." },
    ],
  }),
  component: Connexion,
});
