
package com.devondeck.controller;

import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import com.devondeck.dto.ProfilRequest;
import com.devondeck.dto.ProfilResponse;
import com.devondeck.service.ProfilService;

import jakarta.validation.Valid;

/**
 * Gestion du profil du développeur connecté.
 * Le compte est toujours identifié par le JWT.
 */
@RestController
@RequestMapping("/profil")
public class ProfilController {

    private final ProfilService profilService;

    public ProfilController(ProfilService profilService) {
        this.profilService = profilService;
    }

    /**
     * Récupère le profil du développeur connecté.
     */
    @GetMapping
    public ProfilResponse lire(Authentication authentication) {
        return profilService.lire(authentication.getName());
    }

    /**
     * Crée un profil pour le développeur connecté.
     */
    @PostMapping
    public ResponseEntity<ProfilResponse> creer(
            Authentication authentication,
            @Valid @RequestBody ProfilRequest request) {

        return ResponseEntity.status(HttpStatus.CREATED)
                .body(profilService.creer(
                        authentication.getName(),
                        request
                ));
    }

    /**
     * Modifie les informations du profil existant.
     */
    @PutMapping
    public ProfilResponse modifier(
            Authentication authentication,
            @Valid @RequestBody ProfilRequest request) {

        return profilService.modifier(
                authentication.getName(),
                request
        );
    }

    /**
     * Ajoute ou remplace la photo de profil.
     *
     * Requête multipart/form-data :
     * champ photo = fichier image.
     */
    @PostMapping(
            value = "/photo",
            consumes = MediaType.MULTIPART_FORM_DATA_VALUE
    )
    public ProfilResponse modifierPhoto(
            Authentication authentication,
            @RequestParam("photo") MultipartFile photo) {

        return profilService.modifierPhoto(
                authentication.getName(),
                photo
        );
    }

    /**
     * Supprime la photo de profil du développeur connecté.
     */
    @DeleteMapping("/photo")
    public ProfilResponse supprimerPhoto(Authentication authentication) {

        return profilService.supprimerPhoto(
                authentication.getName()
        );
    }
}
