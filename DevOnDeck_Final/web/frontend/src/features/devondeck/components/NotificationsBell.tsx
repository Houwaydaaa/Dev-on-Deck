import { useCallback, useEffect, useState } from "react";
import { useAuth } from "../context/AuthContext";
import { useWorkspacePanels } from "./WorkspacePanels";
import { API_BASE_URL, authHeaders, DEMO_MODE, readErrorMessage } from "../services/api";

import {
  Bell,
  MessageCircle,
  UserPlus,
  ClipboardCheck,
  Megaphone,
  CheckCheck,
  X,
} from "lucide-react";
function NotificationIcon({ type }: { type: string }) {
  const Icon =
    type === "MESSAGE"
      ? MessageCircle
      : type === "NOUVELLE_CANDIDATURE"
        ? UserPlus
        : type === "STATUT_CANDIDATURE"
          ? ClipboardCheck
          : type === "CONTACT"
            ? Megaphone
            : Bell;
  return (
    <span className="notification-icon">
      <Icon size={18} />
    </span>
  );
}
interface NotificationItem {
  id: number;
  titre: string;
  message: string;
  type: string;
  lue: boolean;
  dateCreation: string;
}

function extractNotifications(data: unknown): NotificationItem[] {
  if (Array.isArray(data)) return data as NotificationItem[];

  if (data && typeof data === "object") {
    const object = data as { content?: unknown; value?: unknown };
    if (Array.isArray(object.content)) return object.content as NotificationItem[];
    if (Array.isArray(object.value)) return object.value as NotificationItem[];
  }

  return [];
}

function formatDate(value: string): string {
  const date = new Date(value);

  if (Number.isNaN(date.getTime())) return value;

  return date.toLocaleString("fr-FR", {
    day: "2-digit",
    month: "2-digit",
    year: "numeric",
    hour: "2-digit",
    minute: "2-digit",
  });
}

export default function NotificationsBell() {
  const { user } = useAuth();
  const ouvrirPanel = useWorkspacePanels();

  const [notifications, setNotifications] = useState<NotificationItem[]>([]);
  const [unreadCount, setUnreadCount] = useState(0);
  const [ready, setReady] = useState(false);
  const [open, setOpen] = useState(false);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");

  const loadNotifications = useCallback(async () => {
    if (!user || DEMO_MODE) return;

    try {
      const headers = authHeaders();

      const [listResponse, countResponse] = await Promise.all([
        fetch(`${API_BASE_URL}/api/notifications`, { headers }),
        fetch(`${API_BASE_URL}/api/notifications/non-lues/count`, { headers }),
      ]);

      if (!listResponse.ok) {
        throw new Error(
          await readErrorMessage(listResponse, "Impossible de charger les notifications."),
        );
      }

      if (!countResponse.ok) {
        throw new Error(
          await readErrorMessage(countResponse, "Impossible de charger le compteur."),
        );
      }

      const listData: unknown = await listResponse.json();
      const countData: unknown = await countResponse.json();

      setReady(true);
      setNotifications(extractNotifications(listData));

      if (typeof countData === "number") {
        setUnreadCount(countData);
      } else if (countData && typeof countData === "object") {
        const value = countData as { count?: number; nombre?: number };
        setUnreadCount(value.count ?? value.nombre ?? 0);
      } else {
        setUnreadCount(0);
      }

      setError("");
    } catch (err) {
      setError(err instanceof Error ? err.message : "Erreur de chargement des notifications.");
    }
  }, [user]);

  useEffect(() => {
    if (!user || DEMO_MODE) return;

    void loadNotifications();

    const interval = window.setInterval(() => {
      void loadNotifications();
    }, 30000);

    return () => window.clearInterval(interval);
  }, [user, loadNotifications]);

  const markAsRead = async (id: number) => {
    setLoading(true);

    try {
      const response = await fetch(`${API_BASE_URL}/api/notifications/${id}/lue`, {
        method: "PATCH",
        headers: authHeaders(),
      });

      if (!response.ok) {
        throw new Error(
          await readErrorMessage(response, "Impossible de marquer la notification comme lue."),
        );
      }

      await loadNotifications();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Une erreur est survenue.");
    } finally {
      setLoading(false);
    }
  };

  const markAllAsRead = async () => {
    setLoading(true);

    try {
      const response = await fetch(`${API_BASE_URL}/api/notifications/lire-tout`, {
        method: "PATCH",
        headers: authHeaders(),
      });

      if (!response.ok) {
        throw new Error(
          await readErrorMessage(
            response,
            "Impossible de marquer toutes les notifications comme lues.",
          ),
        );
      }

      await loadNotifications();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Une erreur est survenue.");
    } finally {
      setLoading(false);
    }
  };

  if (!user || DEMO_MODE || (user.role !== "developpeur" && user.role !== "organisation")) {
    return null;
  }

  return (
    <div
      className="notification-wrapper"
      onKeyDown={(e) => {
        if (e.key === "Escape") setOpen(false);
      }}
    >
      <button
        type="button"
        className="notification-trigger"
        aria-label={`Notifications : ${unreadCount} non lues`}
        aria-expanded={open}
        onClick={() => {
          setOpen((previous) => !previous);
          if (!open) void loadNotifications();
        }}
      >
        <Bell size={21} color="#562882" />

        {unreadCount > 0 && (
          <span className="notification-badge">{unreadCount > 99 ? "99+" : unreadCount}</span>
        )}
      </button>

      {open && (
        <>
          <button
            type="button"
            className="notification-backdrop"
            aria-label="Fermer les notifications"
            onClick={() => setOpen(false)}
          />

          <section className="notification-panel" aria-label="Mes notifications">
            <div className="notification-header">
              <div>
                <h2>Notifications</h2>
                <span>{unreadCount} non lue(s)</span>
              </div>

              <button
                type="button"
                className="notification-close"
                onClick={() => setOpen(false)}
                aria-label="Fermer"
              >
                <X size={20} />
              </button>
            </div>

            {unreadCount > 0 && (
              <button
                type="button"
                className="notification-read-all"
                disabled={loading}
                onClick={() => void markAllAsRead()}
              >
                <CheckCheck size={16} /> Tout marquer comme lu
              </button>
            )}

            {error && (
              <p className="notification-error" role="alert">
                {error}
              </p>
            )}

            <div className="notification-list">
              {notifications.length === 0 ? (
                <p className="notification-empty">
                  {error ? "" : ready ? "Aucune notification pour le moment." : "Chargement…"}
                </p>
              ) : (
                notifications.map((notification) => (
                  <article
                    key={notification.id}
                    className={`notification-item${notification.lue ? "" : " is-unread"}`}
                  >
                    <NotificationIcon type={notification.type} />
                    <div className="notification-item-content">
                      <div className="notification-item-title">
                        <strong>{notification.titre}</strong>
                        {!notification.lue && <span className="notification-unread-dot" />}
                      </div>

                      <p>{notification.message}</p>

                      <time dateTime={notification.dateCreation}>
                        {formatDate(notification.dateCreation)}
                      </time>
                    </div>

                    <div className="notification-actions">
                      {notification.type === "MESSAGE" && (
                        <button
                          type="button"
                          className="notification-read-one notification-open"
                          disabled={loading}
                          onClick={() => {
                            setOpen(false);
                            ouvrirPanel("messages");
                            if (!notification.lue) void markAsRead(notification.id);
                          }}
                        >
                          Ouvrir les messages
                        </button>
                      )}
                      {!notification.lue && (
                        <button
                          type="button"
                          className="notification-read-one"
                          disabled={loading}
                          onClick={() => void markAsRead(notification.id)}
                        >
                          Marquer comme lue
                        </button>
                      )}
                    </div>
                  </article>
                ))
              )}
            </div>
          </section>
        </>
      )}
    </div>
  );
}
