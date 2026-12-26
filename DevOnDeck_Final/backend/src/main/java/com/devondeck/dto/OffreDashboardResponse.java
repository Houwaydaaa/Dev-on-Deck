
package com.devondeck.dto;

import com.devondeck.entity.OffreEmploi;

public record OffreDashboardResponse(
        OffreEmploiResponse offre,
        long nombreCandidatures
) {

    public static OffreDashboardResponse de(
            OffreEmploi offre,
            long nombreCandidatures) {

        return new OffreDashboardResponse(
                OffreEmploiResponse.de(offre),
                nombreCandidatures
        );
    }
}
