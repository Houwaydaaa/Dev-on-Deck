package com.devondeck.entity;

import java.time.LocalDate;

import jakarta.persistence.*;

/**
 * Offre d'emploi proposée aux développeurs (rubrique « Rechercher des offres »).
 * Les listes (missions, profil, compétences, avantages) sont stockées une par ligne, comme les
 * compétences du profil développeur.
 */
@Entity
@Table(name = "offre_emploi")
public class OffreEmploi {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @ManyToOne(fetch = FetchType.LAZY, optional = true)
    @JoinColumn(name = "organisation_id", nullable = true)
    private Organisation organisation;

    @Column(nullable = false, length = 150)
    private String titre;

    @Column(nullable = false, length = 150)
    private String entreprise;

    @Column(nullable = false, length = 100)
    private String lieu;

    @Column(name = "description_courte", nullable = false, length = 500)
    private String descriptionCourte;

    @Column(name = "description_entreprise", length = 500)
    private String descriptionEntreprise;

    @Column(name = "type_contrat", nullable = false, length = 50)
    private String typeContrat;

    @Column(name = "mode_travail", length = 50)
    private String modeTravail;

    @Column(length = 50)
    private String experience;

    @Column(length = 50)
    private String duree;

    @Column(length = 80)
    private String salaire;

    @Column(nullable = false, length = 30)
    private String statut = "OUVERTE";

    @Column(name = "date_publication", nullable = false)
    private LocalDate datePublication;

    @Column(name = "date_limite")
    private LocalDate dateLimite;

    @Column(name = "description_detaillee", columnDefinition = "text")
    private String descriptionDetaillee;

    @Column(columnDefinition = "text")
    private String missions;

    @Column(name = "profil_recherche", columnDefinition = "text")
    private String profilRecherche;

    @Column(columnDefinition = "text")
    private String competences;

    @Column(columnDefinition = "text")
    private String avantages;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getTitre() { return titre; }
    public void setTitre(String titre) { this.titre = titre; }
    public String getEntreprise() { return entreprise; }
    public void setEntreprise(String entreprise) { this.entreprise = entreprise; }
    public String getLieu() { return lieu; }
    public void setLieu(String lieu) { this.lieu = lieu; }
    public String getDescriptionCourte() { return descriptionCourte; }
    public void setDescriptionCourte(String descriptionCourte) { this.descriptionCourte = descriptionCourte; }
    public String getDescriptionEntreprise() { return descriptionEntreprise; }
    public void setDescriptionEntreprise(String descriptionEntreprise) { this.descriptionEntreprise = descriptionEntreprise; }
    public String getTypeContrat() { return typeContrat; }
    public void setTypeContrat(String typeContrat) { this.typeContrat = typeContrat; }
    public String getModeTravail() { return modeTravail; }
    public void setModeTravail(String modeTravail) { this.modeTravail = modeTravail; }
    public String getExperience() { return experience; }
    public void setExperience(String experience) { this.experience = experience; }
    public String getDuree() { return duree; }
    public void setDuree(String duree) { this.duree = duree; }
    public String getSalaire() { return salaire; }
    public void setSalaire(String salaire) { this.salaire = salaire; }
    public String getStatut() { return statut; }
    public void setStatut(String statut) { this.statut = statut; }
    public LocalDate getDatePublication() { return datePublication; }
    public void setDatePublication(LocalDate datePublication) { this.datePublication = datePublication; }
    public LocalDate getDateLimite() { return dateLimite; }
    public void setDateLimite(LocalDate dateLimite) { this.dateLimite = dateLimite; }
    public String getDescriptionDetaillee() { return descriptionDetaillee; }
    public void setDescriptionDetaillee(String descriptionDetaillee) { this.descriptionDetaillee = descriptionDetaillee; }
    public String getMissions() { return missions; }
    public void setMissions(String missions) { this.missions = missions; }
    public String getProfilRecherche() { return profilRecherche; }
    public void setProfilRecherche(String profilRecherche) { this.profilRecherche = profilRecherche; }
    public String getCompetences() { return competences; }
    public void setCompetences(String competences) { this.competences = competences; }
    public String getAvantages() { return avantages; }
    public void setAvantages(String avantages) { this.avantages = avantages; }
    public Organisation getOrganisation() {
    return organisation;
}

     public void setOrganisation(Organisation organisation) {
         this.organisation = organisation;
        }
}
