import { createContext, useContext, useState, type ReactNode } from 'react';
import { Dialog, DialogContent, DialogDescription, DialogHeader, DialogTitle } from '@/components/ui/dialog';
import { EXAMPLE_ACTIVITY } from '../utils/dashboardExamples';
import { useAuth } from '../context/AuthContext';
import Icon from './Icon';
import MessagesPanel, { type Contact } from './MessagesPanel';
export type WorkspacePanel = 'messages' | 'activity';
const PanelContext = createContext<(panel: WorkspacePanel, contact?: Contact) => void>(() => {});
export const useWorkspacePanels = () => useContext(PanelContext);
export default function WorkspacePanels({ children }: { children: ReactNode }) {
  const { user } = useAuth();
  const [panel, setPanel] = useState<WorkspacePanel | null>(null);
  const [contact, setContact] = useState<Contact | null>(null);
  function ouvrir(next: WorkspacePanel, destinataire?: Contact) {
    setContact(destinataire ?? null);
    setPanel(next);
  }
  const allowed = (panel === 'messages' && (user?.role === 'organisation' || user?.role === 'developpeur')) || (panel === 'activity' && user?.role === 'administrateur');
  return <PanelContext.Provider value={ouvrir}>{children}
    <Dialog open={panel !== null && allowed} onOpenChange={(open) => { if (!open) setPanel(null); }}>
      <DialogContent className="workspace-dialog">
        <DialogHeader><DialogTitle>{panel === 'messages' ? 'Messages' : 'Supervision de l’activité'}</DialogTitle><DialogDescription>{panel === 'messages' ? 'Vos conversations privées' : 'Exemple — données fictives'}</DialogDescription></DialogHeader>
        {panel === 'messages' ? <MessagesPanel key={contact?.id ?? 'messages'} contact={contact} /> : <ul className="activity-list">{EXAMPLE_ACTIVITY.map((item) => <li key={item.label}><Icon name={item.icon}/><div><h3>{item.label}</h3><p>{item.detail}</p></div><span>{item.time}</span></li>)}</ul>}
      </DialogContent>
    </Dialog>
  </PanelContext.Provider>;
}
