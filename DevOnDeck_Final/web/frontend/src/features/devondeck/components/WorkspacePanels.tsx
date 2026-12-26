import { createContext, useContext, useState, type ReactNode } from "react";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { useAuth } from "../context/AuthContext";
import MessagesPanel, { type Contact } from "./MessagesPanel";

export type WorkspacePanel = "messages" | "activity";

const PanelContext = createContext<(panel: WorkspacePanel, contact?: Contact) => void>(() => {});

export const useWorkspacePanels = () => useContext(PanelContext);

export default function WorkspacePanels({ children }: { children: ReactNode }) {
  const { user } = useAuth();

  const [panel, setPanel] = useState<WorkspacePanel | null>(null);
  const [contact, setContact] = useState<Contact | null>(null);

  // Ouvre le panneau demandé et mémorise le contact éventuel.
  function ouvrir(next: WorkspacePanel, destinataire?: Contact) {
    setContact(destinataire ?? null);
    setPanel(next);
  }

  // Chaque rôle ne peut ouvrir que les panneaux qui lui sont autorisés.
  const allowed =
    (panel === "messages" &&
      (user?.role === "organisation" || user?.role === "developpeur")) ||
    (panel === "activity" && user?.role === "administrateur");

  return (
    <PanelContext.Provider value={ouvrir}>
      {children}

      <Dialog
        open={panel !== null && allowed}
        onOpenChange={(open) => {
          if (!open) setPanel(null);
        }}
      >
        <DialogContent className="workspace-dialog">
          <DialogHeader>
            <DialogTitle>
              {panel === "messages" ? "Messages" : "Supervision de l'activité"}
            </DialogTitle>

            <DialogDescription>
              {panel === "messages"
                ? "Vos conversations privées"
                : "Suivi de l'activité administrative"}
            </DialogDescription>
          </DialogHeader>

          {panel === "messages" ? (
            <MessagesPanel key={contact?.id ?? "messages"} contact={contact} />
          ) : (
            <p className="activity-empty">
              Aucune donnée d'activité disponible pour le moment.
            </p>
          )}
        </DialogContent>
      </Dialog>
    </PanelContext.Provider>
  );
}