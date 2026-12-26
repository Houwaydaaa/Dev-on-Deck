
package com.devondeck.exception;

import java.util.LinkedHashMap;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice
public class GestionnaireErreurs {

    private static final Logger log =
            LoggerFactory.getLogger(GestionnaireErreurs.class);

    // Construit une réponse d'erreur uniforme.
    private static ResponseEntity<Map<String, Object>> reponse(
            HttpStatus statut, String message) {

        Map<String, Object> corps = new LinkedHashMap<>();
        corps.put("message", message);

        return ResponseEntity.status(statut).body(corps);
    }

    // Gestion des erreurs de validation des champs reçus.
    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<Map<String, Object>> validation(
            MethodArgumentNotValidException e) {

        Map<String, String> champs = new LinkedHashMap<>();

        for (FieldError erreur : e.getBindingResult().getFieldErrors()) {
            champs.putIfAbsent(
                    erreur.getField(),
                    erreur.getDefaultMessage()
            );
        }

        String message = champs.isEmpty()
                ? "Données invalides."
                : champs.values().iterator().next();

        Map<String, Object> corps = new LinkedHashMap<>();
        corps.put("message", message);
        corps.put("fieldErrors", champs);

        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(corps);
    }

    // Gestion des corps JSON absents ou mal formés.
    @ExceptionHandler(HttpMessageNotReadableException.class)
    public ResponseEntity<Map<String, Object>> corpsIllisible(
            HttpMessageNotReadableException e) {

        log.warn("Corps JSON invalide : {}", e.getMessage());

        return reponse(
                HttpStatus.BAD_REQUEST,
                "Corps de la requête invalide."
        );
    }

    // Gestion des arguments incorrects.
    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<Map<String, Object>> argumentInvalide(
            IllegalArgumentException e) {

        return reponse(HttpStatus.BAD_REQUEST, e.getMessage());
    }

    // Gestion des conflits de données.
    @ExceptionHandler({
            EmailDejaUtiliseException.class,
            ConflitException.class
    })
    public ResponseEntity<Map<String, Object>> conflit(RuntimeException e) {
        return reponse(HttpStatus.CONFLICT, e.getMessage());
    }

    // Gestion des identifiants incorrects.
    @ExceptionHandler(IdentifiantsInvalidesException.class)
    public ResponseEntity<Map<String, Object>> identifiants(
            IdentifiantsInvalidesException e) {

        return reponse(HttpStatus.UNAUTHORIZED, e.getMessage());
    }

    // Gestion des limites de requêtes.
    @ExceptionHandler(LimiteRequetesException.class)
    public ResponseEntity<Map<String, Object>> limite(
            LimiteRequetesException e) {

        return reponse(HttpStatus.TOO_MANY_REQUESTS, e.getMessage());
    }

    // Gestion des accès refusés par les services du projet.
    @ExceptionHandler(AccesRefuseException.class)
    public ResponseEntity<Map<String, Object>> accesRefuse(
            AccesRefuseException e) {

        return reponse(HttpStatus.FORBIDDEN, e.getMessage());
    }

    // Gestion des accès refusés par Spring Security.
    @ExceptionHandler(AccessDeniedException.class)
    public ResponseEntity<Map<String, Object>> accesInterdit(
            AccessDeniedException e) {

        return reponse(
                HttpStatus.FORBIDDEN,
                "Vous n'avez pas l'autorisation d'effectuer cette action."
        );
    }

    // Gestion des ressources inexistantes.
    @ExceptionHandler(RessourceIntrouvableException.class)
    public ResponseEntity<Map<String, Object>> introuvable(
            RessourceIntrouvableException e) {

        return reponse(HttpStatus.NOT_FOUND, e.getMessage());
    }
}
