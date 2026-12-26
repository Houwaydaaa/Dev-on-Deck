import { createFileRoute } from "@tanstack/react-router";
import AppLayout from "@/features/devondeck/components/AppLayout";

// Mise en page commune (sidebar + en-tête) ; chaque page enfant applique RequireRole.
export const Route = createFileRoute("/_app")({
  component: AppLayout,
});
