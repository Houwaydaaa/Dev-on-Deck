
package com.devondeck.dto;

import java.util.List;

/**
 * Réponse contenant les informations du profil développeur.
 * Le champ photoUrl permet au frontend d'afficher la photo de profil.
 */
public record ProfilResponse(
        Long id,
        Long utilisateurId,
        String prenom,
        String nom,
        String titreProfessionnel,
        String ville,
        String portfolioUrl,
        String photoUrl,
        String bio,
        String description,
        List<String> competencesPrincipales,
        List<String> competencesSupplementaires,
        List<ExperienceResponse> experiencesProfessionnelles
) {
}
