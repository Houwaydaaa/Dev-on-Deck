
package com.devondeck.dto;

import java.util.List;

public record ProfilResponse(
        Long id,
        String prenom,
        String nom,
        String titreProfessionnel,
        String ville,
        String portfolioUrl,
        String bio,
        String description,
        List<String> competencesPrincipales,
        List<String> competencesSupplementaires,
        List<ExperienceResponse> experiencesProfessionnelles
) {
}
