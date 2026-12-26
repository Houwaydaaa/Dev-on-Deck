package com.devondeck.controller;

import java.util.Map;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import com.devondeck.dto.ModifierStatutOffreRequest;
import com.devondeck.dto.OffreEmploiResponse;
import com.devondeck.dto.PageOffresResponse;
import com.devondeck.service.AdministrationOffreService;

/**
 * API de gestion des offres depuis l'espace administrateur.
 *
 * Toutes les routes sont protégées par SecurityConfig :
 * seul le rôle ADMINISTRATEUR peut les utiliser.
 */
@RestController
@RequestMapping("/api/admin/offres")
public class AdministrationOffreController {

    private final AdministrationOffreService administrationOffreService;

    public AdministrationOffreController(
            AdministrationOffreService administrationOffreService) {

        this.administrationOffreService = administrationOffreService;
    }

    /**
     * GET /api/admin/offres?page=0&size=50
     *
     * Récupère les offres enregistrées dans PostgreSQL.
     */
    @GetMapping
    public ResponseEntity<PageOffresResponse> listerOffres(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "50") int size) {

        return ResponseEntity.ok(
                administrationOffreService.listerOffres(page, size)
        );
    }

    /**
     * PATCH /api/admin/offres/{id}/statut
     *
     * Publier : {"status":"OUVERTE"}
     * Suspendre : {"status":"FERMEE"}
     */
    @PatchMapping("/{id}/statut")
    public ResponseEntity<?> modifierStatut(
            @PathVariable Long id,
            @RequestBody ModifierStatutOffreRequest request) {

        OffreEmploiResponse offre =
                administrationOffreService.modifierStatut(
                        id,
                        request.status()
                );

        return ResponseEntity.ok(Map.of(
                "message", "Statut de l'offre modifié avec succès.",
                "offer", offre
        ));
    }

    /**
     * DELETE /api/admin/offres/{id}
     *
     * Supprime l'offre ou la ferme si elle possède des candidatures.
     */
    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void supprimerOffre(@PathVariable Long id) {

        administrationOffreService.supprimerOffre(id);
    }
}