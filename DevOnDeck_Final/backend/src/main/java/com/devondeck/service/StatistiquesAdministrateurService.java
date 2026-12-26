
package com.devondeck.service;

import java.time.YearMonth;
import java.time.format.TextStyle;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.devondeck.dto.StatistiquesAdministrateurResponse;
import com.devondeck.dto.StatistiquesAdministrateurResponse.MonthlyRegistrationResponse;
import com.devondeck.entity.Role;
import com.devondeck.repository.CandidatureRepository;
import com.devondeck.repository.OffreEmploiRepository;
import com.devondeck.repository.UtilisateurRepository;

@Service
public class StatistiquesAdministrateurService {

    private final UtilisateurRepository utilisateurRepository;
    private final OffreEmploiRepository offreRepository;
    private final CandidatureRepository candidatureRepository;

    public StatistiquesAdministrateurService(
            UtilisateurRepository utilisateurRepository,
            OffreEmploiRepository offreRepository,
            CandidatureRepository candidatureRepository) {

        this.utilisateurRepository = utilisateurRepository;
        this.offreRepository = offreRepository;
        this.candidatureRepository = candidatureRepository;
    }

    /**
     * Calculer les statistiques directement depuis PostgreSQL.
     */
    @Transactional(readOnly = true)
    public StatistiquesAdministrateurResponse obtenirStatistiques() {

        // 1. Statistiques des comptes.
        long totalUsers = utilisateurRepository.count();

        long developers =
                utilisateurRepository.countByRole(Role.DEVELOPPEUR);

        long organizations =
                utilisateurRepository.countByRole(Role.ORGANISATION);

        long administrators =
                utilisateurRepository.countByRole(Role.ADMINISTRATEUR);

        // 2. Statistiques des offres.
        long totalOffers = offreRepository.count();

        long publishedOffers =
                offreRepository.countByStatut("OUVERTE");

        long suspendedOffers =
                offreRepository.countByStatut("FERMEE");

        // 3. Nombre total de candidatures.
        long totalApplications = candidatureRepository.count();

        // 4. Récupérer les inscriptions mensuelles depuis PostgreSQL.
        List<Object[]> monthlyRows =
                utilisateurRepository.compterInscriptionsParMois();

        Map<String, Long> monthlyCounts = new HashMap<>();

        for (Object[] row : monthlyRows) {
            String monthKey = (String) row[0];
            long count = ((Number) row[1]).longValue();

            monthlyCounts.put(monthKey, count);
        }

        // Créer les six derniers mois, même si aucun compte
        // n'a été créé pendant un mois donné.
        YearMonth currentMonth = YearMonth.now();

        List<MonthlyRegistrationResponse> monthlyRegistrations =
                java.util.stream.IntStream.rangeClosed(0, 5)
                        .mapToObj(i -> {
                            YearMonth month = currentMonth.minusMonths(5 - i);

                            String key = month.toString();

                            String label = month.getMonth()
                                    .getDisplayName(
                                            TextStyle.SHORT,
                                            Locale.FRENCH
                                    );

                            // Capitaliser la première lettre du mois.
                            label = label.substring(0, 1).toUpperCase()
                                    + label.substring(1);

                            return new MonthlyRegistrationResponse(
                                    label,
                                    monthlyCounts.getOrDefault(key, 0L)
                            );
                        })
                        .toList();

        return new StatistiquesAdministrateurResponse(
                totalUsers,
                developers,
                organizations,
                administrators,
                totalOffers,
                publishedOffers,
                suspendedOffers,
                totalApplications,
                monthlyRegistrations
        );
    }
}
