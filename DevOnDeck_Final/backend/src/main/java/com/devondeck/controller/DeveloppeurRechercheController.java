
package com.devondeck.controller;

import java.util.List;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.devondeck.dto.DeveloppeurPublicResponse;
import com.devondeck.dto.ProfilResponse;
import com.devondeck.service.DeveloppeurRechercheService;

@RestController
@RequestMapping("/api/developpeurs")
public class DeveloppeurRechercheController {

    private final DeveloppeurRechercheService service;

    public DeveloppeurRechercheController(
            DeveloppeurRechercheService service) {
        this.service = service;
    }

    /**
     * Liste limitée pour les visiteurs et les organisations.
     */
    @GetMapping
    public List<DeveloppeurPublicResponse> lister() {
        return service.lister();
    }

    /**
     * Recherche limitée par compétences.
     */
    @GetMapping("/recherche")
    public List<com.devondeck.dto.DeveloppeurPublicResponse> rechercher(
            @RequestParam(required = false) String competences) {
        return service.rechercher(competences);
    }

    /**
     * Profil complet, accessible uniquement aux organisations.
     */
    @GetMapping("/{id}")
    public ProfilResponse obtenir(@PathVariable Long id) {
        return service.obtenir(id);
    }
}
