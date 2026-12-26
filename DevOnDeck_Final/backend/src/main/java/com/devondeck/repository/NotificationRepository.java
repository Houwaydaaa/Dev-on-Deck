
package com.devondeck.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import com.devondeck.entity.Notification;

public interface NotificationRepository
        extends JpaRepository<Notification, Long> {

    List<Notification> findByUtilisateur_EmailOrderByDateCreationDesc(
            String email
    );

    long countByUtilisateur_EmailAndLueFalse(String email);

    Optional<Notification> findByIdAndUtilisateur_Email(
            Long id,
            String email
    );
}
