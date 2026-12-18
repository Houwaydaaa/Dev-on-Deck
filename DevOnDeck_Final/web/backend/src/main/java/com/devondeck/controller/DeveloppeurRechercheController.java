
package com.devondeck.controller;

import java.util.List;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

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

    @GetMapping
    public List<ProfilResponse> lister() {
        return service.lister();
    }


    @GetMapping("/recherche")
    public List<ProfilResponse> rechercher(
            @org.springframework.web.bind.annotation.RequestParam(required = false)
            String competences) {
        return service.rechercher(competences);
    }

    @GetMapping("/{id}")
    public ProfilResponse obtenir(@PathVariable Long id) {
        return service.obtenir(id);
    }
}
