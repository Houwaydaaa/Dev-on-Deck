
package com.devondeck.repository;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import com.devondeck.entity.Organisation;

public interface OrganisationRepository extends JpaRepository<Organisation, Long> {

    Optional<Organisation> findByEmail(String email);
}
