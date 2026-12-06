import { useState, type FormEvent } from "react";
import Icon from "../components/Icon";

export default function SearchBar({ onSearch }: { onSearch: (terme: string) => void }) {
  const [terme, setTerme] = useState("");

  function envoyer(event: FormEvent) {
    event.preventDefault();
    onSearch(terme);
  }

  return (
    <form className="offres-search" role="search" onSubmit={envoyer}>
      <input
        type="search"
        placeholder="Rechercher une offre ou une compétence..."
        aria-label="Rechercher une offre ou une compétence"
        value={terme}
        onChange={(e) => setTerme(e.target.value)}
      />
      <button type="submit" className="button button--primary"><Icon name="search" size={16} /> Rechercher</button>
    </form>
  );
}
