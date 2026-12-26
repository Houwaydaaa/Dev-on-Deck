import { createFileRoute } from "@tanstack/react-router";
import Inscription from "@/features/devondeck/auth/Inscription";

export const Route = createFileRoute("/inscription")({
  head: () => ({
    meta: [
      { title: "Inscription — DevOnDeck" },
      {
        name: "description",
        content: "Créez votre compte développeur ou organisation sur DevOnDeck.",
      },
      { property: "og:title", content: "Inscription — DevOnDeck" },
      {
        property: "og:description",
        content: "Créez votre compte développeur ou organisation sur DevOnDeck.",
      },
    ],
  }),
  component: Inscription,
});
