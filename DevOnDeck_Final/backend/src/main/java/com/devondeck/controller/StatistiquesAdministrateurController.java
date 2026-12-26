
package com.devondeck.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.devondeck.dto.StatistiquesAdministrateurResponse;
import com.devondeck.service.StatistiquesAdministrateurService;

/**
 * API des statistiques de l'espace administrateur.
 *
 * GET /api/admin/statistiques
 *
 * Cette route est protégée par SecurityConfig :
 * seul l'administrateur peut consulter ces statistiques.
 */
@RestController
@RequestMapping("/api/admin/statistiques")
public class StatistiquesAdministrateurController {

    private final StatistiquesAdministrateurService statistiquesService;

    public StatistiquesAdministrateurController(
            StatistiquesAdministrateurService statistiquesService) {
        this.statistiquesService = statistiquesService;
    }

    @GetMapping
    public ResponseEntity<StatistiquesAdministrateurResponse> obtenirStatistiques() {

        return ResponseEntity.ok(
                statistiquesService.obtenirStatistiques()
        );
    }
}
