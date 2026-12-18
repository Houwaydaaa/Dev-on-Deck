import { useEffect, useState } from 'react';
import { Button } from '@/components/ui/button';
import { useAuth } from '../context/AuthContext';
import { DEMO_MODE } from '../services/api';
import { listerMessages, envoyerMessage, lireMessage, type Message } from '../services/communication';
import './MessagesPanel.css';

export interface Contact { id: number; nom: string }

export default function MessagesPanel({ contact }: { contact: Contact | null }) {
  const { user } = useAuth();
  const [messages, setMessages] = useState<Message[]>([]);
  const [selection, setSelection] = useState<Contact | null>(contact);
  const [contenu, setContenu] = useState('');
  const [erreur, setErreur] = useState('');
  const [envoi, setEnvoi] = useState(false);
  const [chargement, setChargement] = useState(true);
  const monId = Number(user?.id);

  async function charger() {
    try {
      setMessages(await listerMessages());
      setErreur('');
    } catch (e) {
      setErreur(e instanceof Error ? e.message : 'Chargement impossible.');
    } finally {
      setChargement(false);
    }
  }

  useEffect(() => {
    if (DEMO_MODE) { setChargement(false); return; }
    let actif = true;
    async function actualiser() {
      try {
        const resultat = await listerMessages();
        if (actif) setMessages(resultat);
      } catch (e) {
        if (actif) setErreur(e instanceof Error ? e.message : 'Chargement impossible.');
      } finally {
        if (actif) setChargement(false);
      }
    }
    void actualiser();
    const timer = window.setInterval(actualiser, 10000);
    return () => { actif = false; window.clearInterval(timer); };
  }, []);

  const contacts = new Map<number, Contact>();
  if (contact) contacts.set(contact.id, contact);
  for (const m of messages) {
    const autre = m.expediteurId === monId
      ? { id: m.destinataireId, nom: m.destinataireNom }
      : { id: m.expediteurId, nom: m.expediteurNom };
    contacts.set(autre.id, autre);
  }
  const historique = messages.filter(m =>
    selection && (m.expediteurId === selection.id || m.destinataireId === selection.id));

  async function envoyer() {
    if (!selection || !contenu.trim()) return;
    setEnvoi(true);
    try {
      await envoyerMessage(selection.id, contenu.trim());
      setContenu('');
      await charger();
    } catch (e) {
      setErreur(e instanceof Error ? e.message : 'Envoi impossible.');
    } finally { setEnvoi(false); }
  }

  async function lire(id: number) {
    try { await lireMessage(id); await charger(); }
    catch (e) { setErreur(e instanceof Error ? e.message : 'Action impossible.'); }
  }

  if (DEMO_MODE) return <p>Connectez-vous pour utiliser la messagerie.</p>;
  return <div className="communication-panel">
    {erreur && <p role="alert">{erreur}</p>}
    {chargement && <p>Chargement des messages…</p>}
    <Button variant="outline" onClick={() => void charger()}>Actualiser</Button>
    <div className="communication-layout">
      <div className="communication-contacts">
        {Array.from(contacts.values()).map(c => <button type="button" key={c.id}
          aria-pressed={selection?.id === c.id} onClick={() => setSelection(c)}>
          {c.nom}
          {messages.filter(m => m.expediteurId === c.id && m.destinataireId === monId && !m.lue).length > 0 && ' •'}
        </button>)}
        {!chargement && contacts.size === 0 && <p>Aucune conversation.</p>}
      </div>
      {selection ? <section className="communication-conversation">
        <h3>{selection.nom}</h3>
        <div className="communication-history">
          {historique.map(m => <div key={m.id} className={m.expediteurId === monId ? 'communication-mine' : 'communication-received'}>
            <strong>{m.expediteurId === monId ? 'Vous' : m.expediteurNom}</strong>
            <small>{new Date(m.dateCreation).toLocaleString('fr-FR')}</small>
            <p>{m.contenu}</p>
            {m.destinataireId === monId && !m.lue &&
              <Button variant="ghost" onClick={() => void lire(m.id)}>Marquer comme lu</Button>}
            {m.expediteurId === monId && <small>{m.lue ? 'Lu' : 'Envoyé'}</small>}
          </div>)}
        </div>
        <form onSubmit={e => { e.preventDefault(); void envoyer(); }}>
          <textarea aria-label="Votre message" placeholder="Votre message" value={contenu} maxLength={2000}
            rows={3} onChange={e => setContenu(e.target.value)} />
          <Button type="submit" disabled={envoi || !contenu.trim()}>{envoi ? 'Envoi…' : 'Envoyer'}</Button>
        </form>
      </section> : <p>Sélectionnez une conversation.</p>}
    </div>
  </div>;
}
