export const PROGRAMMING_LANGUAGES = [
  "JavaScript",
  "TypeScript",
  "Python",
  "Java",
  "C",
  "C++",
  "C#",
  "PHP",
  "Go",
  "Rust",
  "Kotlin",
  "Swift",
  "Dart",
  "Ruby",
  "SQL",
  "HTML/CSS",
] as const;
export const FRAMEWORK_SUGGESTIONS = [
  "React",
  "Node.js",
  "Express",
  "Angular",
  "Vue",
  "Django",
  "Spring Boot",
  "Laravel",
  "Flutter",
];
export const MAX_PRIMARY_SKILLS = 5;
export const BIO_LIMIT = 500;
export interface Profile {
  nom: string;
  prenom: string;
  titreProfessionnel: string;
  ville: string;
  portfolioUrl: string;
  competencesPrincipales: string[];
  competencesSupplementaires: string[];
  bio: string;
  description: string;
}
export type ProfileErrors = Partial<Record<keyof Profile, string>>;
export const EMPTY_PROFILE: Readonly<Profile> = Object.freeze({
  nom: "",
  prenom: "",
  titreProfessionnel: "",
  ville: "",
  portfolioUrl: "",
  competencesPrincipales: [],
  competencesSupplementaires: [],
  bio: "",
  description: "",
});
// requireSkills : à activer seulement quand le formulaire contient la section compétences (US-10).
export function validateProfile(
  form: Partial<Profile> | null | undefined,
  options: { requireSkills?: boolean } = {},
): ProfileErrors {
  const errors: ProfileErrors = {};
  const required: [keyof Profile, string][] = [
    ["prenom", "Entrez votre prénom"],
    ["nom", "Entrez votre nom"],
    ["titreProfessionnel", "Entrez votre titre professionnel"],
    ["ville", "Entrez votre ville"],
  ];
  for (const [name, message] of required) {
    if (!String(form?.[name] || "").trim()) errors[name] = message;
  }
  if ((form?.titreProfessionnel || "").trim().length > 100)
    errors.titreProfessionnel = "Le titre est trop long.";
  const skills = form?.competencesPrincipales || [];
  if (!skills.length) {
    if (options.requireSkills)
      errors.competencesPrincipales = "Choisissez au moins un langage de programmation.";
  } else if (skills.length > MAX_PRIMARY_SKILLS)
    errors.competencesPrincipales = "Choisissez au maximum 5 langages de programmation.";
  else if (
    new Set(skills).size !== skills.length ||
    skills.some((skill) => !PROGRAMMING_LANGUAGES.some((language) => language === skill))
  )
    errors.competencesPrincipales = "Choisissez des langages dans la liste proposée.";
  if ((form?.bio || "").length > BIO_LIMIT)
    errors.bio = "La bio ne peut pas dépasser 500 caractères.";
  if ((form?.description || "").length > 2000)
    errors.description = "La description ne peut pas dépasser 2000 caractères.";
  const portfolio = (form?.portfolioUrl || "").trim();
  if (portfolio) {
    try {
      if (!["http:", "https:"].includes(new URL(portfolio).protocol))
        errors.portfolioUrl = "Utilisez un lien http ou https.";
    } catch {
      errors.portfolioUrl = "Saisissez une adresse valide (https://...).";
    }
  }
  return errors;
}
export function togglePrimarySkill(skills: string[], skill: string): string[] {
  if (skills.includes(skill)) return skills.filter((item) => item !== skill);
  if (
    skills.length >= MAX_PRIMARY_SKILLS ||
    !PROGRAMMING_LANGUAGES.some((language) => language === skill)
  )
    return skills;
  return [...skills, skill];
}
export function addAdditionalSkill(skills: string[], value: string): string[] {
  const skill = value.trim();
  return !skill || skills.some((item) => item.toLocaleLowerCase() === skill.toLocaleLowerCase())
    ? skills
    : [...skills, skill];
}
export function profileFromAccount(
  saved: Partial<Profile> | null,
  account: { prenom: string; nom: string; ville: string } | null,
): Profile {
  return {
    ...EMPTY_PROFILE,
    titreProfessionnel: saved?.titreProfessionnel || "",
    portfolioUrl: saved?.portfolioUrl || "",
    bio: saved?.bio || "",
    description: saved?.description || "",
    competencesPrincipales: Array.isArray(saved?.competencesPrincipales)
      ? saved.competencesPrincipales
      : [],
    competencesSupplementaires: Array.isArray(saved?.competencesSupplementaires)
      ? saved.competencesSupplementaires
      : [],
    prenom: account?.prenom || "",
    nom: account?.nom || "",
    ville: account?.ville || "",
  };
}
export function cleanProfile<T extends object>(form: T): T {
  return Object.fromEntries(
    Object.entries(form).map(([key, value]) => [
      key,
      typeof value === "string" ? value.trim() : value,
    ]),
  ) as T;
}
