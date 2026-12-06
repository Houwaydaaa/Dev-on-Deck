export const APPLICATION_STATUSES = ['En attente', 'Acceptée', 'Refusée'] as const;
export type ApplicationStatus = typeof APPLICATION_STATUSES[number];
export const EXAMPLE_APPLICATIONS: { title: string; company: string; status: ApplicationStatus }[] = [
  { title: 'Développeuse front-end', company: 'Studio Digital', status: 'Acceptée' },
  { title: 'Développeuse React', company: 'Atlas Tech', status: 'En attente' },
  { title: 'Intégratrice web', company: 'Nova Conseil', status: 'Refusée' },
];
export const EXAMPLE_PUBLISHED_OFFERS = [
  { title: 'Développeur front-end React', city: 'Tunis · CDI', applications: 12 },
  { title: 'Développeuse full-stack', city: 'Ariana · CDI', applications: 8 },
  { title: 'Développeur mobile Flutter', city: 'Télétravail · Mission', applications: 5 },
];
export const EXAMPLE_DEVELOPERS = [
  { name: 'Camille Ben Salem', initials: 'CB', title: 'Développeuse front-end', skills: 'TypeScript · React', match: 94 },
  { name: 'Yassine Mansour', initials: 'YM', title: 'Développeur full-stack', skills: 'JavaScript · Node.js', match: 89 },
  { name: 'Nour Haddad', initials: 'NH', title: 'Développeuse mobile', skills: 'Dart · Flutter', match: 85 },
];
export const EXAMPLE_MESSAGES = [
  { name: 'Camille Ben Salem', subject: 'Offre front-end React', text: 'Bonjour, votre offre front-end m’intéresse. Je suis disponible pour échanger sur les besoins de votre équipe.', time: 'Il y a 20 min' },
  { name: 'Yassine Mansour', subject: 'Disponibilité pour une mission', text: 'Bonjour, je suis disponible pour une mission full-stack. Vous trouverez mes compétences et mon portfolio dans mon profil.', time: 'Il y a 1 h' },
];
export const EXAMPLE_ACTIVITY = [
  { label: 'Nouveau compte développeur', detail: 'Camille Ben Salem', time: 'Il y a 10 min', icon: 'users' as const },
  { label: 'Offre publiée', detail: 'Studio Digital · Front-end React', time: 'Il y a 25 min', icon: 'briefcase' as const },
  { label: 'Candidature reçue', detail: 'Atlas Tech · Full-stack', time: 'Il y a 40 min', icon: 'clipboard' as const },
];
