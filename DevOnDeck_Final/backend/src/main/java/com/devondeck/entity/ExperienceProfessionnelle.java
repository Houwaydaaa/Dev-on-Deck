
package com.devondeck.entity;

import java.time.LocalDate;

import jakarta.persistence.*;

@Entity
@Table(name = "experience_professionnelle")
public class ExperienceProfessionnelle {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "profil_developpeur_id", nullable = false)
    private ProfilDeveloppeur profilDeveloppeur;

    @Column(nullable = false, length = 120)
    private String poste;

    @Column(nullable = false, length = 120)
    private String entreprise;

    @Column(name = "type_contrat", length = 60)
    private String typeContrat;

    @Column(name = "date_debut", nullable = false)
    private LocalDate dateDebut;

    @Column(name = "date_fin")
    private LocalDate dateFin;

    @Column(name = "poste_actuel", nullable = false)
    private boolean posteActuel;

    @Column(columnDefinition = "text")
    private String description;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public ProfilDeveloppeur getProfilDeveloppeur() { return profilDeveloppeur; }
    public void setProfilDeveloppeur(ProfilDeveloppeur profilDeveloppeur) {
        this.profilDeveloppeur = profilDeveloppeur;
    }

    public String getPoste() { return poste; }
    public void setPoste(String poste) { this.poste = poste; }

    public String getEntreprise() { return entreprise; }
    public void setEntreprise(String entreprise) { this.entreprise = entreprise; }

    public String getTypeContrat() { return typeContrat; }
    public void setTypeContrat(String typeContrat) { this.typeContrat = typeContrat; }

    public LocalDate getDateDebut() { return dateDebut; }
    public void setDateDebut(LocalDate dateDebut) { this.dateDebut = dateDebut; }

    public LocalDate getDateFin() { return dateFin; }
    public void setDateFin(LocalDate dateFin) { this.dateFin = dateFin; }

    public boolean isPosteActuel() { return posteActuel; }
    public void setPosteActuel(boolean posteActuel) { this.posteActuel = posteActuel; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
}
