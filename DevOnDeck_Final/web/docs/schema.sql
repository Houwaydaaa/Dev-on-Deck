-- Schéma PostgreSQL de DevOnDeck (facultatif).
-- Le backend crée/complète automatiquement ces tables (spring.jpa.hibernate.ddl-auto=update)
-- et remplit la table "gouvernorat" au démarrage. Ce script sert de référence ou à une
-- installation manuelle (dans ce cas, mettre ddl-auto=validate).

CREATE TABLE IF NOT EXISTS gouvernorat (
    id BIGSERIAL PRIMARY KEY,
    nom VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS utilisateur (
    id BIGSERIAL PRIMARY KEY,
    email VARCHAR(150) NOT NULL UNIQUE,
    mot_de_passe_hache VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL,                 -- DEVELOPPEUR | ORGANISATION | ADMINISTRATEUR
    date_creation TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS developpeur (
    id BIGINT PRIMARY KEY REFERENCES utilisateur(id) ON DELETE CASCADE,
    prenom VARCHAR(80) NOT NULL,
    nom VARCHAR(80) NOT NULL,
    adresse VARCHAR(255) NOT NULL,
    ville VARCHAR(100) NOT NULL,
    gouvernorat_id BIGINT NOT NULL REFERENCES gouvernorat(id)
);

CREATE TABLE IF NOT EXISTS organisation (
    id BIGINT PRIMARY KEY REFERENCES utilisateur(id) ON DELETE CASCADE,
    nom_organisation VARCHAR(150) NOT NULL,
    prenom_contact VARCHAR(80) NOT NULL,
    nom_contact VARCHAR(80) NOT NULL,
    adresse VARCHAR(255) NOT NULL,
    ville VARCHAR(100) NOT NULL,
    gouvernorat_id BIGINT NOT NULL REFERENCES gouvernorat(id)
);

CREATE TABLE IF NOT EXISTS profil_developpeur (
    id BIGSERIAL PRIMARY KEY,
    utilisateur_id BIGINT NOT NULL UNIQUE REFERENCES utilisateur(id) ON DELETE CASCADE,
    prenom VARCHAR(80) NOT NULL,
    nom VARCHAR(80) NOT NULL,
    titre_professionnel VARCHAR(100) NOT NULL,
    ville VARCHAR(100) NOT NULL,
    portfolio_url VARCHAR(250),
    bio VARCHAR(500),
    competences_principales TEXT,
    competences_supplementaires TEXT
);

CREATE TABLE IF NOT EXISTS offre_emploi (
    id BIGSERIAL PRIMARY KEY,
    titre VARCHAR(150) NOT NULL,
    entreprise VARCHAR(150) NOT NULL,
    lieu VARCHAR(100) NOT NULL,
    description_courte VARCHAR(500) NOT NULL,
    description_entreprise VARCHAR(500),
    type_contrat VARCHAR(50) NOT NULL,
    mode_travail VARCHAR(50),
    experience VARCHAR(50),
    duree VARCHAR(50),
    salaire VARCHAR(80),
    statut VARCHAR(30) NOT NULL DEFAULT 'OUVERTE',
    date_publication DATE NOT NULL,
    date_limite DATE,
    description_detaillee TEXT,
    missions TEXT,
    profil_recherche TEXT,
    competences TEXT,
    avantages TEXT
);

INSERT INTO gouvernorat (nom) VALUES
('Ariana'), ('Béja'), ('Ben Arous'), ('Bizerte'), ('Gabès'), ('Gafsa'),
('Jendouba'), ('Kairouan'), ('Kasserine'), ('Kébili'), ('Le Kef'), ('Mahdia'),
('La Manouba'), ('Médenine'), ('Monastir'), ('Nabeul'), ('Sfax'), ('Sidi Bouzid'),
('Siliana'), ('Sousse'), ('Tataouine'), ('Tozeur'), ('Tunis'), ('Zaghouan')
ON CONFLICT (nom) DO NOTHING;
