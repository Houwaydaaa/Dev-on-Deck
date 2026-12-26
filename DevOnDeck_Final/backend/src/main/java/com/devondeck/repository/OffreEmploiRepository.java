
package com.devondeck.repository;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.devondeck.entity.OffreEmploi;

public interface OffreEmploiRepository extends JpaRepository<OffreEmploi, Long> {

    // Récupérer les offres d'une organisation
    Page<OffreEmploi> findByOrganisation_Id(
            Long organisationId,
            Pageable pageable
    );

    // Recherche par mot-clé et compétence
    @Query("""
        SELECT o FROM OffreEmploi o
        WHERE
            (:motCle IS NULL OR :motCle = ''
                OR LOWER(COALESCE(o.titre, '')) LIKE LOWER(CONCAT('%', :motCle, '%'))
                OR LOWER(COALESCE(o.descriptionCourte, '')) LIKE LOWER(CONCAT('%', :motCle, '%'))
                OR LOWER(COALESCE(o.entreprise, '')) LIKE LOWER(CONCAT('%', :motCle, '%')))
            AND
            (:competence IS NULL OR :competence = ''
                OR LOWER(COALESCE(o.competences, '')) LIKE LOWER(CONCAT('%', :competence, '%')))
        """)
    Page<OffreEmploi> rechercherAvecFiltres(
            @Param("motCle") String motCle,
            @Param("competence") String competence,
            Pageable pageable
    );
    // Compter les offres selon leur statut : OUVERTE ou FERMEE.
    long countByStatut(String statut);
}
