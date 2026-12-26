import {
  ArrowRight,
  BarChart3,
  BriefcaseBusiness,
  Building2,
  Check,
  CircleAlert,
  ClipboardList,
  LayoutDashboard,
  LockKeyhole,
  MapPin,
  MessageSquare,
  Activity,
  Menu,
  Plus,
  Pencil,
  Search,
  ShieldCheck,
  UserRound,
  UsersRound,
  X,
  type LucideIcon,
} from "lucide-react";

/** Un seul jeu d'icônes Lucide pour toute l'interface. */
const icons = {
  home: LayoutDashboard,
  user: UserRound,
  users: UsersRound,
  building: Building2,
  shield: ShieldCheck,
  briefcase: BriefcaseBusiness,
  arrow: ArrowRight,
  check: Check,
  alert: CircleAlert,
  lock: LockKeyhole,
  search: Search,
  plus: Plus,
  edit: Pencil,
  chart: BarChart3,
  clipboard: ClipboardList,
  menu: Menu,
  close: X,
  location: MapPin,
  messages: MessageSquare,
  activity: Activity,
} satisfies Record<string, LucideIcon>;

export type IconName = keyof typeof icons;

export default function Icon({
  name,
  size = 20,
  className = "",
}: {
  name: IconName;
  size?: number;
  className?: string;
}) {
  const Component = icons[name] ?? icons.home;
  return (
    <Component
      className={className}
      aria-hidden="true"
      width={size}
      height={size}
      strokeWidth={1.8}
    />
  );
}
