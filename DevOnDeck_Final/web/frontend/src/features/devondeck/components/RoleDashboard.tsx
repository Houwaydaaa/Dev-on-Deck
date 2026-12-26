import DashboardCard, { type DashboardCardProps } from "./DashboardCard";
import Icon, { type IconName } from "./Icon";

interface Props {
  eyebrow: string;
  title: string;
  firstName: string;
  subtitle: string;
  heroTitle: string;
  heroDescription: string;
  cards: DashboardCardProps[];
  icon: IconName;
}

/** Structure commune : seul le contenu change selon le rôle. */
export default function RoleDashboard({
  eyebrow,
  title,
  firstName,
  subtitle,
  heroTitle,
  heroDescription,
  cards,
  icon,
}: Props) {
  return (
    <div className="page dashboard-page">
      <div className="page-heading">
        <span className="eyebrow">{eyebrow}</span>
        <h1>
          {title}
          {firstName ? `, ${firstName}` : ""}
          <span className="heading-dot">.</span>
        </h1>
        <p>{subtitle}</p>
      </div>
      <section className="hero-card">
        <span className="hero-orb hero-orb--one" aria-hidden="true" />
        <span className="hero-orb hero-orb--two" aria-hidden="true" />
        <div className="hero-icon">
          <Icon name={icon} size={23} />
        </div>
        <div className="hero-copy">
          <span className="hero-overline">VOTRE ESPACE DEVONDECK</span>
          <h2>{heroTitle}</h2>
          <p>{heroDescription}</p>
        </div>
      </section>
      <div className="section-heading">
        <h2>Accès rapides</h2>
        <p>Retrouvez les rubriques de votre espace.</p>
      </div>
      <section className="tile-grid" aria-label="Rubriques de l'espace">
        {cards.map((card, index) => (
          <DashboardCard key={card.to} {...card} number={`0${index + 1}`} />
        ))}
      </section>
    </div>
  );
}
