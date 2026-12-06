package com.devondeck.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.devondeck.dto.OffreEmploiResponse;
import com.devondeck.dto.PageOffresResponse;
import com.devondeck.service.OffreEmploiService;

/** Offres d'emploi : lecture réservée aux utilisateurs connectés (JWT), web et mobile. */
@RestController
@RequestMapping("/api/job-offers")
public class OffreEmploiController {

    private final OffreEmploiService service;

    public OffreEmploiController(OffreEmploiService service) {
        this.service = service;
    }

    /** GET /api/job-offers?page=0&size=5 */
    @GetMapping
    public PageOffresResponse lister(@RequestParam(defaultValue = "0") int page,
                                     @RequestParam(defaultValue = "5") int size) {
        return service.lister(page, size);
    }

    /** GET /api/job-offers/{id} : 404 {message} si l'offre n'existe pas. */
    @GetMapping("/{id}")
    public OffreEmploiResponse lire(@PathVariable Long id) {
        return service.lire(id);
    }
}
