
import { API_BASE_URL, authHeaders, readErrorMessage } from "./api";

// Structure d'un message échangé entre deux utilisateurs.
export interface Message {
  id: number;
  expediteurId: number;
  expediteurNom: string;
  destinataireId: number;
  destinataireNom: string;
  contenu: string;
  lue: boolean;
  dateCreation: string;
}

// Fonction centrale pour envoyer les requêtes au backend.
async function requete(
  path: string,
  method = "GET",
  body?: object
): Promise<Response> {
  const response = await fetch(API_BASE_URL + path, {
    method,
    headers: {
      ...authHeaders(),
      "Content-Type": "application/json",
    },

    // Ajouter le body uniquement lorsqu'il est fourni.
    ...(body !== undefined
      ? { body: JSON.stringify(body) }
      : {}),
  });

  // Gestion des erreurs retournées par le serveur.
  if (!response.ok) {
    throw new Error(
      await readErrorMessage(response, "Communication impossible.")
    );
  }

  return response;
}

// Récupérer tous les messages de l'utilisateur connecté.
export async function listerMessages(): Promise<Message[]> {
  return (await requete("/api/messages")).json();
}

// Envoyer un message à un destinataire.
export async function envoyerMessage(
  destinataireId: number,
  contenu: string
): Promise<void> {
  await requete("/api/messages", "POST", {
    destinataireId,
    contenu,
  });
}

// Marquer un message comme lu.
export async function lireMessage(id: number): Promise<void> {
  await requete("/api/messages/" + id + "/lue", "PATCH");
}

// Envoyer une notification à un destinataire.
export async function envoyerNotification(
  destinataireId: number,
  message: string
): Promise<void> {
  await requete("/api/notifications", "POST", {
    destinataireId,
    message,
  });
}
