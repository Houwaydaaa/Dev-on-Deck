import { API_BASE_URL, authHeaders, readErrorMessage } from './api';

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

async function requete(path: string, method = 'GET', body?: object): Promise<Response> {
  const response = await fetch(API_BASE_URL + path, {
    method,
    headers: { ...authHeaders(), 'Content-Type': 'application/json' },
    body: body ? JSON.stringify(body) : undefined,
  });
  if (!response.ok) throw new Error(await readErrorMessage(response, 'Communication impossible.'));
  return response;
}

export async function listerMessages(): Promise<Message[]> {
  return (await requete('/api/messages')).json();
}

export async function envoyerMessage(destinataireId: number, contenu: string): Promise<void> {
  await requete('/api/messages', 'POST', { destinataireId, contenu });
}

export async function lireMessage(id: number): Promise<void> {
  await requete('/api/messages/' + id + '/lue', 'PATCH');
}

export async function envoyerNotification(destinataireId: number, message: string): Promise<void> {
  await requete('/api/notifications', 'POST', { destinataireId, message });
}
