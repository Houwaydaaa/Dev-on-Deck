
package com.devondeck.service;

import com.devondeck.entity.JetonAppareil;
import com.devondeck.repository.JetonAppareilRepository;
import com.google.firebase.FirebaseApp;
import com.google.firebase.messaging.FirebaseMessaging;
import com.google.firebase.messaging.MulticastMessage;
import com.google.firebase.messaging.Notification;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class FirebasePushService {

    private static final Logger logger =
            LoggerFactory.getLogger(FirebasePushService.class);

    private final JetonAppareilRepository jetonRepository;
    private final ObjectProvider<FirebaseApp> firebaseAppProvider;

    public FirebasePushService(
            JetonAppareilRepository jetonRepository,
            ObjectProvider<FirebaseApp> firebaseAppProvider) {
        this.jetonRepository = jetonRepository;
        this.firebaseAppProvider = firebaseAppProvider;
    }

    public void envoyer(String email, String titre, String message) {
        try {
            FirebaseApp app = firebaseAppProvider.getIfAvailable();

            if (app == null) {
                logger.warn("Push ignoré : Firebase n'est pas configuré.");
                return;
            }

            List<JetonAppareil> appareils =
                    jetonRepository.findByUtilisateur_Email(email);

            List<String> tokens = appareils.stream()
                    .map(JetonAppareil::getToken)
                    .filter(token -> token != null && !token.isBlank())
                    .distinct()
                    .toList();

            if (tokens.isEmpty()) {
                logger.info("Aucun appareil enregistré pour {}.", email);
                return;
            }

            MulticastMessage push = MulticastMessage.builder()
                    .setNotification(Notification.builder()
                            .setTitle(titre)
                            .setBody(message)
                            .build())
                    .addAllTokens(tokens)
                    .build();

            var resultat = FirebaseMessaging.getInstance(app)
                    .sendEachForMulticast(push);

            logger.info(
                    "Push envoyé à {} appareil(s), succès : {}, échecs : {}.",
                    tokens.size(),
                    resultat.getSuccessCount(),
                    resultat.getFailureCount()
            );

        } catch (Exception e) {
            logger.error("Erreur lors de l'envoi du push Firebase : {}",
                    e.getMessage());
        }
    }
}
