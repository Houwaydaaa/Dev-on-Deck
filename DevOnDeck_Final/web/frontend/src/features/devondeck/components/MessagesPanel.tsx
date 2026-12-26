
import { Fragment, useEffect, useLayoutEffect, useRef, useState } from "react";
import {
  ArrowLeft,
  Check,
  CheckCheck,
  LoaderCircle,
  MessagesSquare,
  RefreshCw,
  Search,
  Send,
} from "lucide-react";
import { useAuth } from "../context/AuthContext";

import {
  listerMessages,
  envoyerMessage,
  lireMessage,
  type Message,
} from "../services/communication";
import "./MessagesPanel.css";

// Représente un utilisateur avec lequel une conversation est possible.
export interface Contact {
  id: number;
  nom: string;
}

// Représente une conversation et son historique.
interface Fil extends Contact {
  historique: Message[];
  nonLus: number;
}

// Formats des dates et des heures en français.
const heure = new Intl.DateTimeFormat("fr-FR", {
  hour: "2-digit",
  minute: "2-digit",
});

const jour = new Intl.DateTimeFormat("fr-FR", {
  dateStyle: "long",
});

// Affiche les initiales du nom du contact.
function Avatar({ nom }: { nom: string }) {
  return (
    <span className="dm-avatar" aria-hidden="true">
      {nom
        .trim()
        .split(/\s+/)
        .slice(0, 2)
        .map((m) => m[0])
        .join("")
        .toUpperCase()}
    </span>
  );
}

// Regroupe les messages par utilisateur et calcule les messages non lus.
function regrouper(
  messages: Message[],
  monId: number,
  contact: Contact | null
) {
  const fils = new Map<number, Fil>();

  for (const m of messages) {
    const moi = m.expediteurId === monId;
    const id = moi ? m.destinataireId : m.expediteurId;

    const fil: Fil = fils.get(id) ?? {
      id,
      nom: moi ? m.destinataireNom : m.expediteurNom,
      historique: [],
      nonLus: 0,
    };

    fil.historique.push(m);

    if (!moi && !m.lue) {
      fil.nonLus++;
    }

    fils.set(id, fil);
  }

  // Ajoute le contact même si aucun message n'a encore été échangé.
  if (contact && !fils.has(contact.id)) {
    fils.set(contact.id, {
      ...contact,
      historique: [],
      nonLus: 0,
    });
  }

  return fils;
}

export default function MessagesPanel({
  contact,
}: {
  contact: Contact | null;
}) {
  const { user } = useAuth();
  const monId = Number(user?.id);

  const [messages, setMessages] = useState<Message[]>([]);
  const [selection, choisir] = useState(contact?.id);
  const [liste, voirListe] = useState(!contact);
  const [recherche, chercher] = useState("");
  const [textes, ecrire] = useState<Record<number, string>>({});
  const [envoi, setEnvoi] = useState<number>();
  const [erreur, setErreur] = useState("");
  const [action, setAction] = useState("");
  const [chargement, setChargement] = useState(true);

  // Références utilisées pour éviter les réponses obsolètes
  // et gérer automatiquement le défilement des messages.
  const requete = useRef(0);
  const zone = useRef<HTMLDivElement>(null);
  const suivre = useRef(true);

  // Charge les messages depuis le backend.
  async function charger() {
    const numero = ++requete.current;

    try {
      const resultat = await listerMessages();

      // Ignore les réponses d'une ancienne requête.
      if (numero !== requete.current) return;

      resultat.sort(
        (a, b) =>
          Date.parse(b.dateCreation) - Date.parse(a.dateCreation) ||
          b.id - a.id
      );

      setMessages(resultat);

      const dernier = resultat[0];

      if (dernier) {
        setSelectionInitiale(dernier);
      }

      setErreur("");
    } catch (e) {
      if (numero === requete.current) {
        setErreur(
          e instanceof Error ? e.message : "Chargement impossible."
        );
      }
    } finally {
      if (numero === requete.current) {
        setChargement(false);
      }
    }
  }

  // Sélectionne automatiquement le contact du dernier message
  // uniquement si aucune conversation n'est déjà sélectionnée.
  function setSelectionInitiale(m: Message) {
    choisir(
      (id) =>
        id ??
        (m.expediteurId === monId
          ? m.destinataireId
          : m.expediteurId)
    );
  }

  // Chargement initial et actualisation automatique toutes les 10 secondes.
  useEffect(() => {
    void charger();

    const timer = window.setInterval(() => {
      void charger();
    }, 10000);

    return () => {
      requete.current++;
      window.clearInterval(timer);
    };
  }, [monId]);

  // Prépare les conversations et applique le filtre de recherche.
  const fils = regrouper(messages, monId, contact);

  const visibles = Array.from(fils.values()).filter((f) =>
    [f.nom, ...f.historique.map((m) => m.contenu)].some((s) =>
      s.toLowerCase().includes(recherche.trim().toLowerCase())
    )
  );

  const fil = fils.get(selection ?? -1);

  const historique = fil
    ? [...fil.historique].reverse()
    : [];

  const contenu = fil
    ? (textes[fil.id] ?? "")
    : "";

  const dernierId = historique[historique.length - 1]?.id;

  // Réinitialise le suivi du défilement lors du changement de conversation.
  useLayoutEffect(() => {
    suivre.current = true;
  }, [selection, liste]);

  // Descend automatiquement vers le dernier message si l'utilisateur
  // était déjà positionné en bas de la conversation.
  useLayoutEffect(() => {
    if (zone.current && suivre.current) {
      zone.current.scrollTop = zone.current.scrollHeight;
    }
  }, [selection, liste, dernierId]);

  // Envoie un message au contact sélectionné.
  async function envoyer() {
    if (!fil || !contenu.trim() || envoi !== undefined) return;

    const id = fil.id;

    setEnvoi(id);
    setAction("");

    try {
      await envoyerMessage(id, contenu.trim());

      // Vide le champ après un envoi réussi.
      ecrire((t) => ({
        ...t,
        [id]: "",
      }));

      await charger();
    } catch (e) {
      setAction(
        fil.nom +
          " — " +
          (e instanceof Error ? e.message : "Envoi impossible.")
      );
    } finally {
      setEnvoi(undefined);
    }
  }

  // Marque un message reçu comme lu.
  async function lire(id: number) {
    setAction("");

    try {
      await lireMessage(id);
      await charger();
    } catch (e) {
      setAction(
        e instanceof Error ? e.message : "Action impossible."
      );
    }
  }

  return (
    <div className="dm">
      {(action || erreur) && (
        <div role="alert">{action || erreur}</div>
      )}

      <div className="dm-grid" data-list={liste || !fil}>
        {/* Liste des conversations */}
        <div className="dm-list">
          <div className="dm-bar">
            <label>
              <Search size={17} />

              <input
                type="search"
                aria-label="Rechercher une conversation"
                placeholder="Rechercher…"
                value={recherche}
                onChange={(e) => chercher(e.target.value)}
              />
            </label>

            <button
              type="button"
              aria-label="Actualiser"
              title="Actualiser"
              onClick={() => void charger()}
            >
              <RefreshCw size={17} />
            </button>
          </div>

          <div className="dm-scroll">
            {visibles.map((f) => {
              const m = f.historique[0];

              return (
                <button
                  className="dm-row"
                  type="button"
                  key={f.id}
                  aria-pressed={f.id === selection}
                  onClick={() => {
                    choisir(f.id);
                    voirListe(false);
                  }}
                >
                  <Avatar nom={f.nom} />

                  <span>
                    <strong>{f.nom}</strong>

                    <small>
                      {m
                        ? (m.expediteurId === monId ? "Vous : " : "") +
                          m.contenu
                        : "Nouvelle conversation"}
                    </small>
                  </span>

                  <span>
                    {m && (
                      <time title={jour.format(new Date(m.dateCreation))}>
                        {heure.format(new Date(m.dateCreation))}
                      </time>
                    )}

                    {f.nonLus > 0 && (
                      <b aria-label={f.nonLus + " non lus"}>
                        {f.nonLus}
                      </b>
                    )}
                  </span>
                </button>
              );
            })}

            {!visibles.length && (
              <div className="dm-empty">
                {chargement
                  ? "Chargement des messages…"
                  : erreur
                    ? "Réessayez avec Actualiser."
                    : fils.size
                      ? "Aucun résultat."
                      : "Aucune conversation."}
              </div>
            )}
          </div>
        </div>

        {/* Conversation sélectionnée */}
        {fil ? (
          <section key={fil.id} className="dm-chat">
            <div className="dm-bar">
              <button
                type="button"
                className="dm-back"
                aria-label="Retour aux conversations"
                onClick={() => voirListe(true)}
              >
                <ArrowLeft size={20} />
              </button>

              <Avatar nom={fil.nom} />

              <strong>{fil.nom}</strong>

              <button
                type="button"
                className="dm-back"
                aria-label="Actualiser les messages"
                onClick={() => void charger()}
              >
                <RefreshCw size={17} />
              </button>
            </div>

            <div
              ref={zone}
              className="dm-scroll"
              onScroll={(e) => {
                const el = e.currentTarget;

                suivre.current =
                  el.scrollHeight -
                    el.clientHeight -
                    el.scrollTop <
                  64;
              }}
            >
              {!historique.length && (
                <div className="dm-empty">
                  {chargement
                    ? "Chargement…"
                    : "Écrivez le premier message."}
                </div>
              )}

              {historique.map((m, i) => {
                const moi = m.expediteurId === monId;
                const date = new Date(m.dateCreation);
                const label = jour.format(date);

                // Vérifie que le message précédent existe avant
                // d'accéder à sa date pour éviter TS2532.
                const messagePrecedente =
                  i > 0 ? historique[i - 1] : undefined;

                const afficherDate =
                  !messagePrecedente ||
                  label !==
                    jour.format(
                      new Date(messagePrecedente.dateCreation)
                    );

                return (
                  <Fragment key={m.id}>
                    {afficherDate && (
                      <div className="dm-date">{label}</div>
                    )}

                    <div className="dm-bubble" data-mine={moi}>
                      <div dir="auto">{m.contenu}</div>

                      <small>
                        <time>{heure.format(date)}</time>

                        {moi ? (
                          m.lue ? (
                            <>
                              <CheckCheck size={15} />
                              Lu
                            </>
                          ) : (
                            <>
                              <Check size={14} />
                              Envoyé
                            </>
                          )
                        ) : (
                          !m.lue && (
                            <button
                              type="button"
                              onClick={() => void lire(m.id)}
                            >
                              Marquer comme lu
                            </button>
                          )
                        )}
                      </small>
                    </div>
                  </Fragment>
                );
              })}
            </div>

            {/* Formulaire d'envoi */}
            <form
              onSubmit={(e) => {
                e.preventDefault();
                void envoyer();
              }}
            >
              <textarea
                aria-label="Votre message"
                placeholder="Écrire un message…"
                rows={1}
                maxLength={2000}
                value={contenu}
                readOnly={envoi === fil.id}
                onChange={(e) => {
                  const value = e.target.value;

                  ecrire((t) => ({
                    ...t,
                    [fil.id]: value,
                  }));
                }}
                onKeyDown={(e) => {
                  if (
                    e.key === "Enter" &&
                    !e.shiftKey &&
                    !e.nativeEvent.isComposing
                  ) {
                    e.preventDefault();

                    if (!e.repeat) {
                      void envoyer();
                    }
                  }
                }}
              />

              <button
                type="submit"
                aria-label={
                  envoi === fil.id ? "Envoi…" : "Envoyer"
                }
                disabled={
                  envoi !== undefined || !contenu.trim()
                }
              >
                {envoi === fil.id ? (
                  <LoaderCircle className="animate-spin" />
                ) : (
                  <Send size={19} />
                )}
              </button>
            </form>
          </section>
        ) : (
          <div className="dm-empty">
            <MessagesSquare size={36} />{" "}
            {chargement
              ? "Chargement…"
              : "Vos échanges apparaîtront ici."}
          </div>
        )}
      </div>
    </div>
  );
}
