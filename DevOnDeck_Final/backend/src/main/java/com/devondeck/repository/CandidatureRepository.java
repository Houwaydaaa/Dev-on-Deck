
package com.devondeck.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import com.devondeck.entity.Candidature;

public interface CandidatureRepository extends JpaRepository<Candidature, Long> {

    boolean existsByDeveloppeur_IdAndOffreEmploi_Id(
            Long developpeurId,
            Long offreEmploiId
    );

    List<Candidature> findByDeveloppeur_IdOrderByDateCandidatureDesc(
            Long developpeurId
    );

    long countByOffreEmploi_Id(Long offreEmploiId);

    List<Candidature> findByOffreEmploi_IdOrderByDateCandidatureDesc(
            Long offreEmploiId
    );
}
