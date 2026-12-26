package com.devondeck.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import com.devondeck.entity.ProfilDeveloppeur;

/**
 * Accès aux profils pour le matching (US-27).
 * La jointure « JOIN FETCH » charge profils et comptes en une seule requête SQL :
 * sans elle, Hibernate lancerait une requête supplémentaire par développeur.
 */
public interface ProfilMatchingRepository extends JpaRepository<ProfilDeveloppeur, Long> {

    @Query("SELECT p FROM ProfilDeveloppeur p JOIN FETCH p.utilisateur")
    List<ProfilDeveloppeur> findAllAvecUtilisateur();
}
