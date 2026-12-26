
package com.devondeck.controller;

import java.util.Map;

import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import com.devondeck.dto.InscriptionDeveloppeurRequest;
import com.devondeck.dto.InscriptionOrganisationRequest;
import com.devondeck.service.InscriptionService;

import jakarta.validation.Valid;

/**
 * Inscriptions publiques :
 * POST /inscription/developpeur
 * POST /inscription/organisation
 */
@RestController
@RequestMapping("/inscription")
public class InscriptionController {

    private final InscriptionService inscriptionService;

    public InscriptionController(InscriptionService inscriptionService) {
        this.inscriptionService = inscriptionService;
    }

    /**
     * Inscription développeur sans photo.
     *
     * Conserve le fonctionnement JSON existant.
     */
    @PostMapping(
            value = "/developpeur",
            consumes = MediaType.APPLICATION_JSON_VALUE
    )
    public ResponseEntity<Map<String, String>> inscrireDeveloppeur(
            @Valid @RequestBody InscriptionDeveloppeurRequest req) {

        inscriptionService.inscrireDeveloppeur(req);

        return ResponseEntity.status(HttpStatus.CREATED)
                .body(Map.of(
                        "message",
                        "Inscription développeur réussie !"
                ));
    }

    /**
     * Inscription développeur avec photo facultative.
     *
     * Le formulaire multipart contient :
     * - donnees : les informations du compte au format JSON.
     * - photo : l'image facultative du développeur.
     */
    @PostMapping(
            value = "/developpeur",
            consumes = MediaType.MULTIPART_FORM_DATA_VALUE
    )
    public ResponseEntity<Map<String, String>> inscrireDeveloppeurAvecPhoto(
            @Valid @RequestPart("donnees") InscriptionDeveloppeurRequest req,
            @RequestPart(value = "photo", required = false) MultipartFile photo) {

        inscriptionService.inscrireDeveloppeur(req, photo);

        return ResponseEntity.status(HttpStatus.CREATED)
                .body(Map.of(
                        "message",
                        "Inscription développeur réussie !"
                ));
    }

    /**
     * Inscription organisation.
     *
     * Cette fonctionnalité reste identique.
     */
    @PostMapping(
            value = "/organisation",
            consumes = MediaType.APPLICATION_JSON_VALUE
    )
    public ResponseEntity<Map<String, String>> inscrireOrganisation(
            @Valid @RequestBody InscriptionOrganisationRequest req) {

        inscriptionService.inscrireOrganisation(req);

        return ResponseEntity.status(HttpStatus.CREATED)
                .body(Map.of(
                        "message",
                        "Inscription organisation réussie !"
                ));
    }
}
