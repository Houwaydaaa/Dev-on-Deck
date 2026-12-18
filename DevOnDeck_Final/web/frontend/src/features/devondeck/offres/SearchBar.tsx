
import { useState, type FormEvent } from "react";
import Icon from "../components/Icon";

interface SearchBarProps {
  onSearch: (motCle: string, competence: string) => void;
}

export default function SearchBar({ onSearch }: SearchBarProps) {
  const [terme, setTerme] = useState("");
  const [competence, setCompetence] = useState("");

  function envoyer(event: FormEvent) {
    event.preventDefault();
    onSearch(terme.trim(), competence.trim());
  }

  function reinitialiser() {
    setTerme("");
    setCompetence("");
    onSearch("", "");
  }

  return (
    <form className="offres-search" role="search" onSubmit={envoyer}>
      <input
        type="search"
        placeholder="Rechercher une offre ou une entreprise..."
        aria-label="Rechercher une offre ou une entreprise"
        value={terme}
        onChange={(e) => setTerme(e.target.value)}
      />

      <input
        type="text"
        placeholder="Filtrer par compétence (ex : Java, React...)"
        aria-label="Filtrer par compétence"
        value={competence}
        onChange={(e) => setCompetence(e.target.value)}
      />

      <button type="submit" className="button button--primary">
        <Icon name="search" size={16} /> Rechercher
      </button>

      <button
        type="button"
        className="button button--quiet"
        onClick={reinitialiser}
      >
        Réinitialiser
      </button>
    </form>
  );
}
