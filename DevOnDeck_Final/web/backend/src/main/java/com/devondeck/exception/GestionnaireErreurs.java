
package com.devondeck.exception;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

import java.util.LinkedHashMap;
import java.util.Map;

@RestControllerAdvice
public class GestionnaireErreurs {

    private static final Logger log =
            LoggerFactory.getLogger(GestionnaireErreurs.class);

    private static ResponseEntity<Map<String, Object>> reponse(
            HttpStatus statut, String message) {

        Map<String, Object> corps = new LinkedHashMap<>();
        corps.put("message", message);
        return ResponseEntity.status(statut).body(corps);
    }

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

    @ExceptionHandler(HttpMessageNotReadableException.class)
    public ResponseEntity<Map<String, Object>> corpsIllisible(
            HttpMessageNotReadableException e) {

        log.error("Erreur de lecture du corps JSON :", e);

        return reponse(
                HttpStatus.BAD_REQUEST,
                "Corps de la requête invalide."
        );
    }

    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<Map<String, Object>> argumentInvalide(
            IllegalArgumentException e) {

        return reponse(HttpStatus.BAD_REQUEST, e.getMessage());
    }

    @ExceptionHandler({
            EmailDejaUtiliseException.class,
            ConflitException.class
    })
    public ResponseEntity<Map<String, Object>> conflit(RuntimeException e) {
        return reponse(HttpStatus.CONFLICT, e.getMessage());
    }

    @ExceptionHandler(IdentifiantsInvalidesException.class)
    public ResponseEntity<Map<String, Object>> identifiants(
            IdentifiantsInvalidesException e) {

        return reponse(HttpStatus.UNAUTHORIZED, e.getMessage());
    }

    @ExceptionHandler(LimiteRequetesException.class)
    public ResponseEntity<Map<String, Object>> limite(LimiteRequetesException e) {
        return reponse(HttpStatus.TOO_MANY_REQUESTS, e.getMessage());
    }

    @ExceptionHandler(AccesRefuseException.class)
    public ResponseEntity<Map<String, Object>> accesRefuse(
            AccesRefuseException e) {

        return reponse(HttpStatus.FORBIDDEN, e.getMessage());
    }

    @ExceptionHandler(RessourceIntrouvableException.class)
    public ResponseEntity<Map<String, Object>> introuvable(
            RessourceIntrouvableException e) {

        return reponse(HttpStatus.NOT_FOUND, e.getMessage());
    }
}
