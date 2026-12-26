
package com.devondeck.repository;

import com.devondeck.entity.ProfilDeveloppeur;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface ProfilDeveloppeurRepository extends JpaRepository<ProfilDeveloppeur, Long> {

    Optional<ProfilDeveloppeur> findByUtilisateurId(Long utilisateurId);

    boolean existsByUtilisateurId(Long utilisateurId);

    @Query(value = """
        SELECT p.*
        FROM profil_developpeur p
        WHERE :competences IS NULL
           OR TRIM(:competences) = ''
           OR string_to_array(
               LOWER(
                   COALESCE(p.competences_principales, '') || E'\\n' ||
                   COALESCE(p.competences_supplementaires, '')
               ),
               E'\\n'
           ) && string_to_array(
               REGEXP_REPLACE(
                   LOWER(TRIM(:competences)),
                   '[[:space:]]*,[[:space:]]*',
                   ',',
                   'g'
               ),
               ','
           )
        """, nativeQuery = true)
    List<ProfilDeveloppeur> rechercherParCompetences(
            @Param("competences") String competences
    );
}