package com.devondeck.controller;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.devondeck.dto.ProfilRequest;
import com.devondeck.dto.ProfilResponse;
import com.devondeck.service.ProfilService;

import jakarta.validation.Valid;

/** Profil du développeur connecté (le compte vient du JWT). */
@RestController
@RequestMapping("/profil")
public class ProfilController {

    private final ProfilService profilService;

    public ProfilController(ProfilService profilService) {
        this.profilService = profilService;
    }

    /** 200 + profil, ou 404 si le développeur n'a pas encore créé son profil. */
    @GetMapping
    public ProfilResponse lire(Authentication authentication) {
        return profilService.lire(authentication.getName());
    }

    /** 201 à la création, 409 si le profil existe déjà. */
    @PostMapping
    public ResponseEntity<ProfilResponse> creer(Authentication authentication,
                                                @Valid @RequestBody ProfilRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(profilService.creer(authentication.getName(), request));
    }

    /** Met à jour le profil existant. */
    @PutMapping
    public ProfilResponse modifier(Authentication authentication,
                                   @Valid @RequestBody ProfilRequest request) {
        return profilService.modifier(authentication.getName(), request);
    }
}
