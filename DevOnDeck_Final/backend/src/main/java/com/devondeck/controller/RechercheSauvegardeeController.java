
package com.devondeck.controller;

import java.util.List;

import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.devondeck.dto.PageOffresResponse;
import com.devondeck.dto.RechercheSauvegardeeRequest;
import com.devondeck.dto.RechercheSauvegardeeResponse;
import com.devondeck.service.RechercheSauvegardeeService;

@RestController
@RequestMapping("/api/recherches-sauvegardees")
public class RechercheSauvegardeeController {

    private final RechercheSauvegardeeService service;

    public RechercheSauvegardeeController(
            RechercheSauvegardeeService service) {
        this.service = service;
    }

    // Enregistrer une recherche
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public RechercheSauvegardeeResponse creer(
            @RequestBody RechercheSauvegardeeRequest demande,
            Authentication authentication) {

        return service.creer(demande, authentication.getName());
    }

    // Lister les recherches du développeur connecté
    @GetMapping
    public List<RechercheSauvegardeeResponse> lister(
            Authentication authentication) {

        return service.lister(authentication.getName());
    }

    // Relancer une recherche sauvegardée
    @GetMapping("/{id}/relancer")
    public PageOffresResponse relancer(
            @PathVariable Long id,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "5") int size,
            Authentication authentication) {

        return service.relancer(
                id,
                authentication.getName(),
                page,
                size
        );
    }

    // Supprimer une recherche sauvegardée
    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void supprimer(
            @PathVariable Long id,
            Authentication authentication) {

        service.supprimer(id, authentication.getName());
    }
}
