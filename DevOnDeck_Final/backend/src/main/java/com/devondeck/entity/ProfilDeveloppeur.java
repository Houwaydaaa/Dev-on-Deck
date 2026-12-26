
package com.devondeck.entity;

import java.util.ArrayList;
import java.util.List;

import jakarta.persistence.*;

/**
 * Profil public d'un développeur (US-08).
 * Contient les informations personnelles et professionnelles,
 * ainsi que le chemin de sa photo de profil.
 */
@Entity
@Table(name = "profil_developpeur")
public class ProfilDeveloppeur {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @OneToOne(optional = false)
    @JoinColumn(name = "utilisateur_id", nullable = false, unique = true)
    private Utilisateur utilisateur;

    @Column(nullable = false, length = 80)
    private String prenom;

    @Column(nullable = false, length = 80)
    private String nom;

    @Column(name = "titre_professionnel", nullable = false, length = 100)
    private String titreProfessionnel;

    @Column(nullable = false, length = 100)
    private String ville;

    @Column(name = "portfolio_url", length = 250)
    private String portfolioUrl;

    // URL publique de la photo enregistrée sur le serveur.
    @Column(name = "photo_url", length = 500)
    private String photoUrl;

    @Column(length = 500)
    private String bio;

    @Column(columnDefinition = "text")
    private String description;

    // Compétences séparées par des retours à la ligne.
    @Column(name = "competences_principales", columnDefinition = "text")
    private String competencesPrincipales;

    @Column(name = "competences_supplementaires", columnDefinition = "text")
    private String competencesSupplementaires;

    // Un profil peut avoir plusieurs expériences professionnelles.
    @OneToMany(
        mappedBy = "profilDeveloppeur",
        cascade = CascadeType.ALL,
        orphanRemoval = true
    )
    private List<ExperienceProfessionnelle> experiencesProfessionnelles =
            new ArrayList<>();

    // Getters et setters.

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Utilisateur getUtilisateur() {
        return utilisateur;
    }

    public void setUtilisateur(Utilisateur utilisateur) {
        this.utilisateur = utilisateur;
    }

    public String getPrenom() {
        return prenom;
    }

    public void setPrenom(String prenom) {
        this.prenom = prenom;
    }

    public String getNom() {
        return nom;
    }

    public void setNom(String nom) {
        this.nom = nom;
    }

    public String getTitreProfessionnel() {
        return titreProfessionnel;
    }

    public void setTitreProfessionnel(String titreProfessionnel) {
        this.titreProfessionnel = titreProfessionnel;
    }

    public String getVille() {
        return ville;
    }

    public void setVille(String ville) {
        this.ville = ville;
    }

    public String getPortfolioUrl() {
        return portfolioUrl;
    }

    public void setPortfolioUrl(String portfolioUrl) {
        this.portfolioUrl = portfolioUrl;
    }

    // Accès à l'URL de la photo de profil.
    public String getPhotoUrl() {
        return photoUrl;
    }

    public void setPhotoUrl(String photoUrl) {
        this.photoUrl = photoUrl;
    }

    public String getBio() {
        return bio;
    }

    public void setBio(String bio) {
        this.bio = bio;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getCompetencesPrincipales() {
        return competencesPrincipales;
    }

    public void setCompetencesPrincipales(String competencesPrincipales) {
        this.competencesPrincipales = competencesPrincipales;
    }

    public String getCompetencesSupplementaires() {
        return competencesSupplementaires;
    }

    public void setCompetencesSupplementaires(String competencesSupplementaires) {
        this.competencesSupplementaires = competencesSupplementaires;
    }

    public List<ExperienceProfessionnelle> getExperiencesProfessionnelles() {
        return experiencesProfessionnelles;
    }

    public void setExperiencesProfessionnelles(
            List<ExperienceProfessionnelle> experiencesProfessionnelles) {

        this.experiencesProfessionnelles.clear();

        if (experiencesProfessionnelles != null) {
            for (ExperienceProfessionnelle experience : experiencesProfessionnelles) {
                experience.setProfilDeveloppeur(this);
                this.experiencesProfessionnelles.add(experience);
            }
        }
    }
}
