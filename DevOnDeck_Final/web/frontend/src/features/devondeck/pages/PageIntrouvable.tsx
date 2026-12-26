
import { Link } from "@tanstack/react-router";

// Page affichée lorsqu'une adresse demandée n'existe pas.
export default function PageIntrouvable() {
  return (
    <main
      style={{
        minHeight: "100vh",
        display: "flex",
        flexDirection: "column",
        justifyContent: "center",
        alignItems: "center",
        padding: "24px",
        textAlign: "center",
        background: "#f9f6fb",
      }}
    >
      <h1 style={{ fontSize: "72px", color: "#7b2d8e", margin: 0 }}>
        404
      </h1>

      <h2 style={{ fontSize: "26px", marginTop: "12px" }}>
        Page introuvable
      </h2>

      <p style={{ color: "#666", marginTop: "12px" }}>
        Désolé, la page que vous recherchez n'existe pas ou n'est plus disponible.
      </p>

      <Link
        to="/"
        style={{
          marginTop: "24px",
          padding: "12px 24px",
          background: "#7b2d8e",
          color: "#fff",
          borderRadius: "10px",
          textDecoration: "none",
          fontWeight: 600,
        }}
      >
        Retour à l'accueil
      </Link>
    </main>
  );
}
