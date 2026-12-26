package com.devondeck.dto;

import java.util.List;

/** Classement des développeurs pour une offre (US-27), du meilleur au moins bon pourcentage. */
public record ClassementMatchingResponse(
        Long offreId,
        String offreTitre,
        List<String> competencesRequises,
        boolean evaluable,
        int total,
        List<MatchingResponse> developpeurs
) {
}
