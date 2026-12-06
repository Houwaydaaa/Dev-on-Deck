package com.devondeck.repository;

import com.devondeck.entity.ProfilDeveloppeur;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface ProfilDeveloppeurRepository extends JpaRepository<ProfilDeveloppeur, Long> {
    Optional<ProfilDeveloppeur> findByUtilisateurId(Long utilisateurId);

    boolean existsByUtilisateurId(Long utilisateurId);
}
