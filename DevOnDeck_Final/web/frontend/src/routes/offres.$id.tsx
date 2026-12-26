import { createFileRoute } from "@tanstack/react-router";
import PublicOffreDetailsPage from "../features/devondeck/accueil/PublicOffreDetailsPage";

// Route publique pour consulter les détails d'une offre.
export const Route = createFileRoute("/offres/$id")({
  component: PublicOffreDetailsRoute,
});

function PublicOffreDetailsRoute() {
  // Récupérer l'identifiant depuis l'URL.
  const { id } = Route.useParams();
  const identifiant = Number(id);

  // Vérifier que l'identifiant est un entier positif.
  if (!Number.isInteger(identifiant) || identifiant <= 0) {
    return <p>Identifiant d'offre invalide.</p>;
  }

  // Afficher les détails de l'offre.
  return <PublicOffreDetailsPage id={identifiant} />;
}