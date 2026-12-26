
package com.devondeck.dto;

import java.time.LocalDate;

public record ExperienceResponse(
        Long id,
        String poste,
        String entreprise,
        String typeContrat,
        LocalDate dateDebut,
        LocalDate dateFin,
        boolean posteActuel,
        String description
) {
}
