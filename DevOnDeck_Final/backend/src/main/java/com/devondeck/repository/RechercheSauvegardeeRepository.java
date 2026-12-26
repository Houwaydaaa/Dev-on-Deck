
package com.devondeck.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import com.devondeck.entity.RechercheSauvegardee;

public interface RechercheSauvegardeeRepository
        extends JpaRepository<RechercheSauvegardee, Long> {

    List<RechercheSauvegardee>
    findByDeveloppeur_IdOrderByDateCreationDesc(Long developpeurId);

    Optional<RechercheSauvegardee>
    findByIdAndDeveloppeur_Email(Long id, String email);

}
