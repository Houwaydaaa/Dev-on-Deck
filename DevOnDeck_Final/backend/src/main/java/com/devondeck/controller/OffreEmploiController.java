
package com.devondeck.controller;

import java.util.List;

import jakarta.validation.Valid;

import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.devondeck.dto.OffreDashboardResponse;
import com.devondeck.dto.OffreEmploiRequest;
import com.devondeck.dto.OffreEmploiResponse;
import com.devondeck.dto.PageOffresResponse;
import com.devondeck.service.CandidatureService;
import com.devondeck.service.CandidatureService.CandidatureRecueResponse;
import com.devondeck.service.OffreEmploiService;

@RestController
@RequestMapping("/api/job-offers")
public class OffreEmploiController {

    private final OffreEmploiService service;
    private final CandidatureService candidatureService;

    public OffreEmploiController(
            OffreEmploiService service,
            CandidatureService candidatureService) {
        this.service = service;
        this.candidatureService = candidatureService;
    }

    // Lister et rechercher les offres d'emploi (accès public).
    @GetMapping
    public PageOffresResponse lister(
            @RequestParam(required = false) String motCle,
            @RequestParam(required = false) String competence,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "5") int size) {

        if ((motCle != null && !motCle.isBlank())
                || (competence != null && !competence.isBlank())) {
            return service.rechercher(motCle, competence, page, size);
        }

        return service.lister(page, size);
    }

    // Consulter les détails d'une offre (accès public).
    @GetMapping("/{id}")
    public OffreEmploiResponse lire(@PathVariable Long id) {
        return service.lire(id);
    }

    // Consulter les candidatures reçues par l'organisation connectée.
    @GetMapping("/{id}/candidatures")
    public List<CandidatureRecueResponse> candidaturesRecues(
            @PathVariable Long id,
            Authentication authentication) {

        return candidatureService.candidaturesRecues(
                id,
                authentication.getName()
        );
    }

    // Créer une offre avec validation automatique des données reçues.
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public OffreEmploiResponse creer(
            @Valid @RequestBody OffreEmploiRequest demande,
            Authentication authentication) {

        return service.creer(demande, authentication.getName());
    }

    // Consulter les offres appartenant à l'organisation connectée.
    @GetMapping("/mes-offres")
    public PageOffresResponse mesOffres(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "5") int size,
            Authentication authentication) {

        return service.listerMesOffres(
                authentication.getName(), page, size
        );
    }

    // Consulter le tableau de bord des offres de l'organisation.
    @GetMapping("/mes-offres/dashboard")
    public List<OffreDashboardResponse> mesOffresDashboard(
            Authentication authentication) {

        return service.listerMesOffresDashboard(
                authentication.getName()
        );
    }

    // Modifier une offre avec validation des données reçues.
    @PutMapping("/{id}")
    public OffreEmploiResponse modifier(
            @PathVariable Long id,
            @Valid @RequestBody OffreEmploiRequest demande,
            Authentication authentication) {

        return service.modifier(
                id, demande, authentication.getName()
        );
    }

    // Supprimer ou clôturer une offre selon les règles du service.
    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void supprimer(
            @PathVariable Long id,
            Authentication authentication) {

        service.supprimer(id, authentication.getName());
    }
}
