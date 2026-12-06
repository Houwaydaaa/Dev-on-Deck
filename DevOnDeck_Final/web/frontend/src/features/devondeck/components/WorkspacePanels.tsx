import { createContext, useContext, useState, type ReactNode } from 'react';
import { Button } from '@/components/ui/button';
import { Dialog, DialogContent, DialogDescription, DialogHeader, DialogTitle } from '@/components/ui/dialog';
import { EXAMPLE_ACTIVITY, EXAMPLE_MESSAGES } from '../utils/dashboardExamples';
import { useAuth } from '../context/AuthContext';
import Icon from './Icon';
export type WorkspacePanel = 'messages' | 'activity';
const PanelContext = createContext<(panel: WorkspacePanel) => void>(() => {});
export const useWorkspacePanels = () => useContext(PanelContext);
export default function WorkspacePanels({ children }: { children: ReactNode }) {
  const { user } = useAuth();
  const [panel, setPanel] = useState<WorkspacePanel | null>(null);
  const [selected, setSelected] = useState(0);
  const allowed = (panel === 'messages' && user?.role === 'organisation') || (panel === 'activity' && user?.role === 'administrateur');
  const message = EXAMPLE_MESSAGES[selected];
  return <PanelContext.Provider value={setPanel}>{children}
    <Dialog open={panel !== null && allowed} onOpenChange={(open) => { if (!open) setPanel(null); }}>
      <DialogContent className="workspace-dialog">
        <DialogHeader><DialogTitle>{panel === 'messages' ? 'Messages' : 'Supervision de l’activité'}</DialogTitle><DialogDescription>Exemple — données fictives</DialogDescription></DialogHeader>
        {panel === 'messages' ? <div className="message-layout"><div className="message-threads">{EXAMPLE_MESSAGES.map((item, index) => <Button variant="ghost" key={item.name} className={`message-thread ${index === selected ? 'is-selected' : ''}`} onClick={() => setSelected(index)}><strong>{item.name}</strong><span>{item.subject}</span></Button>)}</div>{message && <article className="message-detail"><h3>{message.subject}</h3><p className="secondary-text">{message.name} · {message.time}</p><p>{message.text}</p></article>}</div> : <ul className="activity-list">{EXAMPLE_ACTIVITY.map((item) => <li key={item.label}><Icon name={item.icon}/><div><h3>{item.label}</h3><p>{item.detail}</p></div><span>{item.time}</span></li>)}</ul>}
      </DialogContent>
    </Dialog>
  </PanelContext.Provider>;
}
