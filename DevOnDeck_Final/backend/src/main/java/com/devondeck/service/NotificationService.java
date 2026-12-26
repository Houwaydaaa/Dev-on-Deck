
package com.devondeck.service;

import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.devondeck.dto.NotificationResponse;
import com.devondeck.dto.EnvoyerNotificationRequest;
import com.devondeck.entity.Role;
import com.devondeck.exception.AccesRefuseException;
import com.devondeck.entity.Notification;
import com.devondeck.entity.Utilisateur;
import com.devondeck.exception.RessourceIntrouvableException;
import com.devondeck.repository.NotificationRepository;
import com.devondeck.repository.UtilisateurRepository;

@Service
public class NotificationService {

    private final NotificationRepository notificationRepository;
    private final UtilisateurRepository utilisateurRepository;
    private final FirebasePushService firebasePushService;
    private final LimiteRequetesService limite;

    public NotificationService(
            NotificationRepository notificationRepository,
            UtilisateurRepository utilisateurRepository,
            FirebasePushService firebasePushService, LimiteRequetesService limite) {
        this.notificationRepository = notificationRepository;
        this.utilisateurRepository = utilisateurRepository;
        this.firebasePushService = firebasePushService;
        this.limite = limite;
    }

    @Transactional
    public void creerPourEmail(
            String email,
            String titre,
            String message,
            String type) {

        Utilisateur utilisateur = utilisateurRepository.findByEmail(email)
                .orElseThrow(() -> new RessourceIntrouvableException(
                        "Utilisateur introuvable."));

        Notification notification = new Notification();
        notification.setUtilisateur(utilisateur);
        notification.setTitre(titre);
        notification.setMessage(message);
        notification.setType(type);
        notification.setLue(false);

        notificationRepository.save(notification);

        // Envoi push : une erreur FCM ne bloque pas la notification en base.
        firebasePushService.envoyer(email, titre, message);
    }

    @Transactional
    public void envoyer(String email, EnvoyerNotificationRequest request) {
        Utilisateur organisation = utilisateurRepository.findByEmail(email)
                .orElseThrow(() -> new RessourceIntrouvableException("Compte introuvable."));
        if (organisation.getRole() != Role.ORGANISATION) {
            throw new AccesRefuseException("Action réservée aux organisations.");
        }
        Utilisateur destinataire = utilisateurRepository.findById(request.destinataireId())
                .orElseThrow(() -> new RessourceIntrouvableException("Destinataire introuvable."));
        if (destinataire.getRole() != Role.DEVELOPPEUR) {
            throw new AccesRefuseException("Le destinataire doit être un développeur.");
        }
        limite.verifier("notification:" + organisation.getId(), 10, 60000);
        limite.verifier("notification:" + organisation.getId() + ":" + destinataire.getId(), 1, 60000);
        creerPourEmail(destinataire.getEmail(), "Notification d’une organisation",
                request.message().strip(), "CONTACT");
    }

    @Transactional(readOnly = true)
    public List<NotificationResponse> mesNotifications(String email) {
        return notificationRepository
                .findByUtilisateur_EmailOrderByDateCreationDesc(email)
                .stream()
                .map(NotificationResponse::de)
                .toList();
    }

    @Transactional(readOnly = true)
    public long nombreNonLues(String email) {
        return notificationRepository
                .countByUtilisateur_EmailAndLueFalse(email);
    }

    @Transactional
    public NotificationResponse marquerCommeLue(Long id, String email) {
        Notification notification = notificationRepository
                .findByIdAndUtilisateur_Email(id, email)
                .orElseThrow(() -> new RessourceIntrouvableException(
                        "Notification introuvable."));

        notification.setLue(true);

        return NotificationResponse.de(
                notificationRepository.save(notification));
    }

    @Transactional
    public void marquerToutesCommeLues(String email) {
        List<Notification> notifications = notificationRepository
                .findByUtilisateur_EmailOrderByDateCreationDesc(email);

        notifications.stream()
                .filter(n -> !n.isLue())
                .forEach(n -> n.setLue(true));

        notificationRepository.saveAll(notifications);
    }
}
