
package com.devondeck.dto;

import java.time.LocalDate;

import com.devondeck.entity.OffreEmploi;

/**
 * Réponse envoyée au frontend pour présenter une offre d'emploi.
 * Cette classe transforme une entité OffreEmploi en données DTO.
 */
public record OffreEmploiResponse(
        Long id,
        Long organisationId,
        String titre,
        String entreprise,
        String lieu,
        String descriptionCourte,
        String descriptionEntreprise,
        String typeContrat,
        String modeTravail,
        String experience,
        String duree,
        String salaire,
        String statut,
        LocalDate datePublication,
        LocalDate dateLimite,
        String descriptionDetaillee,
        String missions,
        String profilRecherche,
        String competences,
        String avantages
) {

    /**
     * Construit une réponse à partir d'une offre enregistrée en base.
     */
    public static OffreEmploiResponse de(OffreEmploi offre) {
        return new OffreEmploiResponse(
                offre.getId(),
                offre.getOrganisation() != null
                        ? offre.getOrganisation().getId()
                        : null,
                offre.getTitre(),
                offre.getEntreprise(),
                offre.getLieu(),
                offre.getDescriptionCourte(),
                offre.getDescriptionEntreprise(),
                offre.getTypeContrat(),
                offre.getModeTravail(),
                offre.getExperience(),
                offre.getDuree(),
                offre.getSalaire(),
                offre.getStatut(),
                offre.getDatePublication(),
                offre.getDateLimite(),
                offre.getDescriptionDetaillee(),
                offre.getMissions(),
                offre.getProfilRecherche(),
                offre.getCompetences(),
                offre.getAvantages()
        );
    }
}
