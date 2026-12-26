
package com.devondeck.dto;

import java.time.LocalDate;

public record OffreEmploiRequest(
        String titre,
        String lieu,
        String descriptionCourte,
        String descriptionEntreprise,
        String typeContrat,
        String modeTravail,
        String experience,
        String duree,
        String salaire,
        LocalDate dateLimite,
        String descriptionDetaillee,
        String missions,
        String profilRecherche,
        String competences,
        String avantages
) {
}
