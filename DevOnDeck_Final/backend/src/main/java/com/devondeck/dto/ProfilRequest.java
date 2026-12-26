
package com.devondeck.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

import java.util.List;

/** Corps JSON de POST /profil et PUT /profil (profil développeur, US-08). */
public record ProfilRequest(

        @NotBlank(message = "Le prénom est obligatoire")
        @Size(max = 80, message = "Le prénom : 80 caractères maximum")
        String prenom,

        @NotBlank(message = "Le nom est obligatoire")
        @Size(max = 80, message = "Le nom : 80 caractères maximum")
        String nom,

        @NotBlank(message = "Le titre professionnel est obligatoire")
        @Size(max = 100, message = "Le titre professionnel : 100 caractères maximum")
        String titreProfessionnel,

        @NotBlank(message = "La ville est obligatoire")
        @Size(max = 100, message = "La ville : 100 caractères maximum")
        String ville,

        @Size(max = 250, message = "Le lien du portfolio : 250 caractères maximum")
        String portfolioUrl,

        @Size(max = 500, message = "La bio : 500 caractères maximum")
        String bio,

        @Size(max = 2000, message = "La description : 2000 caractères maximum")
        String description,

        @Size(max = 5, message = "5 langages principaux maximum")
        List<String> competencesPrincipales,

        List<String> competencesSupplementaires,

        // Liste des expériences professionnelles (20 maximum)
        @Valid
        @Size(max = 20, message = "20 expériences professionnelles maximum")
        List<ExperienceRequest> experiencesProfessionnelles

) {
}
