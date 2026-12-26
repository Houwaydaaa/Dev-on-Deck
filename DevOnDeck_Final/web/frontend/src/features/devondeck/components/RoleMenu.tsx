import { Link } from "@tanstack/react-router";
import { useAuth } from "../context/AuthContext";
import { getNavigationForRole } from "../utils/navigation";
import Icon from "./Icon";
import { Button } from "@/components/ui/button";
import { useWorkspacePanels } from "./WorkspacePanels";

/** US-07-T04 : seuls les liens du rôle connecté s'affichent. */
export default function RoleMenu({ onNavigate }: { onNavigate: () => void }) {
  const { user } = useAuth();
  const openPanel = useWorkspacePanels();
  return (
    <nav className="side-nav" aria-label="Menu principal">
      <p className="nav-caption">Menu principal</p>
      {getNavigationForRole(user?.role).map(({ path, label, icon, end, panel }) =>
        panel ? (
          <Button
            key={label}
            variant="ghost"
            className="side-link"
            onClick={() => {
              onNavigate();
              openPanel(panel);
            }}
          >
            <Icon name={icon} size={19} />
            <span>{label}</span>
          </Button>
        ) : (
          <Link
            key={path}
            to={path as "/"}
            activeOptions={{ exact: Boolean(end), includeSearch: false }}
            onClick={onNavigate}
            className="side-link"
            activeProps={{ className: "side-link is-active" }}
          >
            <Icon name={icon} size={19} />
            <span>{label}</span>
          </Link>
        ),
      )}
    </nav>
  );
}
