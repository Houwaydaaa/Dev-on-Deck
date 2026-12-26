
package com.devondeck.repository;

import java.util.Optional;

import com.devondeck.entity.Developpeur;
import org.springframework.data.jpa.repository.JpaRepository;

public interface DeveloppeurRepository extends JpaRepository<Developpeur, Long> {

    Optional<Developpeur> findByEmail(String email);
}
