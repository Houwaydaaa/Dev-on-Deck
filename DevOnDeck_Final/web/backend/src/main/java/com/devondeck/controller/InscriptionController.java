package com.devondeck.controller;

import java.util.Map;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.devondeck.dto.InscriptionDeveloppeurRequest;
import com.devondeck.dto.InscriptionOrganisationRequest;
import com.devondeck.service.InscriptionService;

import jakarta.validation.Valid;

/** Inscriptions publiques : POST /inscription/developpeur et /inscription/organisation. */
@RestController
@RequestMapping("/inscription")
public class InscriptionController {

    private final InscriptionService inscriptionService;

    public InscriptionController(InscriptionService inscriptionService) {
        this.inscriptionService = inscriptionService;
    }

    @PostMapping("/developpeur")
    public ResponseEntity<Map<String, String>> inscrireDeveloppeur(
            @Valid @RequestBody InscriptionDeveloppeurRequest req) {
        inscriptionService.inscrireDeveloppeur(req);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(Map.of("message", "Inscription développeur réussie !"));
    }

    @PostMapping("/organisation")
    public ResponseEntity<Map<String, String>> inscrireOrganisation(
            @Valid @RequestBody InscriptionOrganisationRequest req) {
        inscriptionService.inscrireOrganisation(req);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(Map.of("message", "Inscription organisation réussie !"));
    }
}
