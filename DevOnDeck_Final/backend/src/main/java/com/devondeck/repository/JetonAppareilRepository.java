
package com.devondeck.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import com.devondeck.entity.JetonAppareil;

public interface JetonAppareilRepository
        extends JpaRepository<JetonAppareil, Long> {

    Optional<JetonAppareil> findByToken(String token);

    List<JetonAppareil> findByUtilisateur_Email(String email);

    void deleteByUtilisateur_EmailAndToken(
            String email,
            String token
    );
}
