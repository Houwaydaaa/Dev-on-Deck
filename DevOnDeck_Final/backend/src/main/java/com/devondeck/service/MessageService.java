package com.devondeck.service;

import com.devondeck.dto.*;
import com.devondeck.entity.*;
import com.devondeck.exception.*;
import com.devondeck.repository.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;

@Service
public class MessageService {
    private final MessageRepository messageRepository;
    private final UtilisateurRepository utilisateurRepository;
    private final AuthService authService;
    private final NotificationService notificationService;

    public MessageService(MessageRepository messageRepository,
                          UtilisateurRepository utilisateurRepository,
                          AuthService authService, NotificationService notificationService) {
        this.messageRepository = messageRepository;
        this.utilisateurRepository = utilisateurRepository;
        this.authService = authService;
        this.notificationService = notificationService;
    }

    @Transactional
    public MessageResponse envoyer(String email, MessageRequest request) {
        Utilisateur expediteur = authService.parEmail(email);
        Utilisateur destinataire = utilisateurRepository.findById(request.destinataireId())
                .orElseThrow(() -> new RessourceIntrouvableException("Destinataire introuvable."));
        boolean organisationVersDev = expediteur.getRole() == Role.ORGANISATION
                && destinataire.getRole() == Role.DEVELOPPEUR;
        boolean reponseDev = expediteur.getRole() == Role.DEVELOPPEUR
                && destinataire.getRole() == Role.ORGANISATION
                && messageRepository.existsByExpediteur_IdAndDestinataire_Id(
                        destinataire.getId(), expediteur.getId());
        if (!organisationVersDev && !reponseDev) {
            throw new AccesRefuseException("Vous ne pouvez pas ouvrir cette conversation.");
        }
        String contenu = request.contenu().strip();
        if (contenu.isBlank() || contenu.length() > 2000) {
            throw new IllegalArgumentException("Le message doit contenir entre 1 et 2000 caractères.");
        }
        Message message = new Message();
        message.setExpediteur(expediteur);
        message.setDestinataire(destinataire);
        message.setContenu(contenu);
        MessageResponse resultat = MessageResponse.de(messageRepository.save(message));
        // Ne pas divulguer le texte privé dans une notification push.
        notificationService.creerPourEmail(destinataire.getEmail(), "Nouveau message",
                "Vous avez reçu un message. Consultez votre messagerie.", "MESSAGE");
        return resultat;
    }

    @Transactional(readOnly = true)
    public List<MessageResponse> mesMessages(String email) {
        Long id = authService.parEmail(email).getId();
        return messageRepository.findByExpediteur_IdOrDestinataire_IdOrderByDateCreationAsc(id, id)
                .stream().map(MessageResponse::de).toList();
    }

    @Transactional
    public MessageResponse lire(String email, Long id) {
        Message message = messageRepository.findByIdAndDestinataire_Id(id, authService.parEmail(email).getId())
                .orElseThrow(() -> new RessourceIntrouvableException("Message introuvable."));
        message.setLue(true);
        return MessageResponse.de(messageRepository.save(message));
    }
}
