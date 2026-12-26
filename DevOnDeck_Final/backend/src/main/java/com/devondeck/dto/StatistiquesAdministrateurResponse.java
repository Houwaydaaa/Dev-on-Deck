
package com.devondeck.dto;

import java.util.List;

/**
 * Données statistiques envoyées à l'espace administrateur.
 */
public record StatistiquesAdministrateurResponse(
        long totalUsers,
        long developers,
        long organizations,
        long administrators,
        long totalOffers,
        long publishedOffers,
        long suspendedOffers,
        long totalApplications,
        List<MonthlyRegistrationResponse> monthlyRegistrations
) {
    /**
     * Nombre de nouvelles inscriptions pour un mois.
     */
    public record MonthlyRegistrationResponse(
            String month,
            long users
    ) {}
}
