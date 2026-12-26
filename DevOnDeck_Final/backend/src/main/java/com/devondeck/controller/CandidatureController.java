
package com.devondeck.controller;

import java.util.List;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;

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
            @Valid @RequestBody CandidatureRequest demande,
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
            @Valid @RequestBody ChangerStatutCandidatureRequest demande,
            Authentication authentication) {

        return service.changerStatut(
                id,
                demande.statut(),
                authentication.getName()
        );
    }

    // Validation de l'identifiant de l'offre avant toute candidature.
    public record CandidatureRequest(

            @NotNull(message = "L'identifiant de l'offre est obligatoire.")
            @Positive(message = "L'identifiant de l'offre doit être positif.")
            Long offreEmploiId
    ) {
    }
}
