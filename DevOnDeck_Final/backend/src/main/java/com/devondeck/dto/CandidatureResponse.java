package com.devondeck.dto;

import java.time.LocalDateTime;

import com.devondeck.entity.Candidature;

public record CandidatureResponse(
        Long id,
        Long offreEmploiId,
        String titreOffre,
        LocalDateTime dateCandidature,
        String statut
) {

    public static CandidatureResponse de(Candidature candidature) {
        return new CandidatureResponse(
                candidature.getId(),
                candidature.getOffreEmploi().getId(),
                candidature.getOffreEmploi().getTitre(),
                candidature.getDateCandidature(),
                candidature.getStatut()
        );
    }
}