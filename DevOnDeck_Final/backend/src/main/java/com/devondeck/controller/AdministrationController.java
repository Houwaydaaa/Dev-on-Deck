package com.devondeck.controller;

import java.util.List;
import java.util.Map;

import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import com.devondeck.dto.CompteAdministrateurResponse;
import com.devondeck.dto.ModifierStatutCompteRequest;
import com.devondeck.service.AdministrationService;

import jakarta.validation.Valid;

/**
 * API de gestion des comptes de l'espace administrateur.
 *
 * Les routes sont protégées par SecurityConfig :
 * seul le rôle ADMINISTRATEUR peut les utiliser.
 */
@RestController
@RequestMapping("/api/admin/comptes")
public class AdministrationController {

    private final AdministrationService administrationService;

    public AdministrationController(AdministrationService administrationService) {
        this.administrationService = administrationService;
    }

    /**
     * GET /api/admin/comptes
     * Retourne les développeurs et organisations.
     */
    @GetMapping
    public ResponseEntity<List<CompteAdministrateurResponse>> listerComptes() {

        return ResponseEntity.ok(
                administrationService.listerComptes()
        );
    }

    /**
     * PATCH /api/admin/comptes/{id}/statut
     * Exemple de corps JSON : {"status":"SUSPENDU"}
     */
    @PatchMapping("/{id}/statut")
    public ResponseEntity<?> modifierStatut(
            @PathVariable Long id,
            @Valid @RequestBody ModifierStatutCompteRequest request,
            Authentication authentication) {

        CompteAdministrateurResponse compte =
                administrationService.modifierStatut(
                        id,
                        request.status(),
                        authentication.getName()
                );

        return ResponseEntity.ok(Map.of(
                "message", "Statut du compte modifié avec succès.",
                "account", compte
        ));
    }
}