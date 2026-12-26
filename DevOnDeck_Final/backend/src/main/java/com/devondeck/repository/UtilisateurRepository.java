
package com.devondeck.repository;

import com.devondeck.entity.Role;
import com.devondeck.entity.Utilisateur;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;
import java.util.Optional;

public interface UtilisateurRepository extends JpaRepository<Utilisateur, Long> {

    // Recherche d'un utilisateur par son adresse e-mail.
    Optional<Utilisateur> findByEmail(String email);

    // Vérifie si une adresse e-mail existe déjà.
    boolean existsByEmail(String email);

    // Compte les utilisateurs selon leur rôle.
    long countByRole(Role role);

    /**
     * Calcule le nombre de nouvelles inscriptions par mois.
     *
     * PostgreSQL retourne :
     * - row[0] : mois au format YYYY-MM ;
     * - row[1] : nombre d'inscriptions.
     *
     * On récupère les six derniers mois, mois actuel inclus.
     */
    @Query(value = """
            SELECT TO_CHAR(date_creation, 'YYYY-MM') AS mois,
                   COUNT(*) AS nombre
            FROM utilisateur
            WHERE date_creation >=
                  DATE_TRUNC('month', CURRENT_DATE) - INTERVAL '5 months'
            GROUP BY TO_CHAR(date_creation, 'YYYY-MM')
            ORDER BY mois
            """, nativeQuery = true)
    List<Object[]> compterInscriptionsParMois();
}
