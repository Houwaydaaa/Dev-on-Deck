
package com.devondeck.controller;

import java.util.List;

import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import com.devondeck.dto.CandidatureResponse;
import com.devondeck.dto.ChangerStatutCandidatureRequest;
import com.devondeck.service.CandidatureService;

@RestController
@RequestMapping("/api/candidatures")
public class CandidatureController {

    private final CandidatureService service;

    public CandidatureController(CandidatureService service) {
        this.service = service;
    }

    // Envoyer une candidature (US-19)
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public CandidatureResponse postuler(
            @RequestBody CandidatureRequest demande,
            Authentication authentication) {

        return service.postuler(
                demande.offreEmploiId(),
                authentication.getName()
        );
    }

    // Récupérer les candidatures du développeur connecté (US-20)
    @GetMapping
    public List<CandidatureResponse> mesCandidatures(
            Authentication authentication) {

        return service.mesCandidatures(authentication.getName());
    }

    // Modifier le statut d'une candidature (US-22)
    @PatchMapping("/{id}/statut")
    @ResponseStatus(HttpStatus.OK)
    public CandidatureResponse changerStatut(
            @PathVariable Long id,
            @RequestBody ChangerStatutCandidatureRequest demande,
            Authentication authentication) {

        return service.changerStatut(
                id,
                demande.statut(),
                authentication.getName()
        );
    }

    public record CandidatureRequest(Long offreEmploiId) {
    }
}
