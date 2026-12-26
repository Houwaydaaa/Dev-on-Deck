package com.devondeck.repository;

import com.devondeck.entity.Message;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface MessageRepository extends JpaRepository<Message, Long> {
    List<Message> findByExpediteur_IdOrDestinataire_IdOrderByDateCreationAsc(Long expediteur, Long destinataire);
    Optional<Message> findByIdAndDestinataire_Id(Long id, Long destinataire);
    boolean existsByExpediteur_IdAndDestinataire_Id(Long expediteur, Long destinataire);
}
