import { Link } from "@tanstack/react-router";
import Icon, { type IconName } from "./Icon";

export interface DashboardCardProps {
  title: string;
  description: string;
  to: string;
  icon: IconName;
}

/** Une seule carte réutilisée dans les trois espaces. */
export default function DashboardCard({
  title,
  description,
  to,
  icon,
  number,
}: DashboardCardProps & { number: string }) {
  return (
    <Link className="dashboard-tile" to={to as "/"}>
      <div className="tile-top">
        <span className="tile-icon">
          <Icon name={icon} size={22} />
        </span>
        <span className="tile-number">{number}</span>
      </div>
      <h3>{title}</h3>
      <p>{description}</p>
      <span className="tile-action">
        Ouvrir <Icon name="arrow" size={16} />
      </span>
    </Link>
  );
}
