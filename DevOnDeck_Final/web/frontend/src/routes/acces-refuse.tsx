import { createFileRoute } from "@tanstack/react-router";
import AccesRefuse from "@/features/devondeck/pages/AccesRefuse";

export const Route = createFileRoute("/acces-refuse")({
  head: () => ({
    meta: [
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
      { title: "Accès non autorisé — DevOnDeck" },
      { name: "description", content: "Cette page n’est pas accessible avec votre rôle." },
      { property: "og:title", content: "Accès non autorisé — DevOnDeck" },
      { property: "og:description", content: "Cette page n’est pas accessible avec votre rôle." },
    ],
  }),
  component: AccesRefuse,
});
