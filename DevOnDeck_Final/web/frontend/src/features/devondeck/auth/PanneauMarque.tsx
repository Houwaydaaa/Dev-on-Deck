import styles from "./Inscription.module.css";

/** Panneau violet de gauche : logo, slogan et description (commun à la connexion et aux inscriptions). */
export default function PanneauMarque({
  slogan,
  description,
}: {
  slogan?: [string, string];
  description?: string;
}) {
  const [ligne1, ligne2] = slogan ?? ["Trouvez le bon profil.", "Lancez votre projet."];
  return (
    <aside className={styles["panneau"]}>
      <div className={styles["logo"]}>
        <svg width="48" height="48" viewBox="0 0 46 46" aria-hidden="true">
          <defs>
            <linearGradient id="degradeLogo" x1="0" y1="0" x2="1" y2="1">
              <stop offset="0" stopColor="#8E3AA8" />
              <stop offset="1" stopColor="#E0566A" />
            </linearGradient>
          </defs>
          <path d="M8 6 H24 A17 17 0 0 1 24 40 H8 Z" fill="url(#degradeLogo)" />
          <ellipse
            cx="23"
            cy="23"
            rx="21"
            ry="9"
            transform="rotate(-25 23 23)"
            fill="none"
            stroke="#F7A98B"
            strokeWidth="2"
          />
          <text x="14" y="28" fontSize="13" fontWeight="700" fill="white">
            &lt;/&gt;
          </text>
        </svg>
        <span className={styles["logoTexte"]}>
          DevOn<span>Deck</span>
        </span>
      </div>

      <p className={styles["devise"]}>Connect • Build • Launch</p>

      <h1 className={styles["slogan"]}>
        {ligne1}
        <br />
        {ligne2}
      </h1>

      <p className={styles["description"]}>
        {description ??
          "Les développeurs présentent leurs compétences, les organisations publient leurs postes, et le matching fait le reste."}
      </p>
    </aside>
  );
}
