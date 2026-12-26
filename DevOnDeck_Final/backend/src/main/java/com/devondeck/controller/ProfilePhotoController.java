package com.devondeck.controller;

import org.springframework.core.io.Resource;
import org.springframework.http.CacheControl;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.devondeck.service.ProfilePhotoStorageService;

/**
 * Contrôleur public de consultation des photos de profil.
 *
 * Les fichiers restent stockés sur le serveur.
 * Cette route permet de les afficher dans Flutter ou sur le Web.
 */
@RestController
@RequestMapping("/media/profile-photos")
public class ProfilePhotoController {

    private final ProfilePhotoStorageService photoStorageService;

    public ProfilePhotoController(
            ProfilePhotoStorageService photoStorageService) {

        this.photoStorageService = photoStorageService;
    }

    /**
     * Retourne une photo à partir de son nom de fichier.
     */
    @GetMapping("/{nomFichier:.+}")
    public ResponseEntity<Resource> afficherPhoto(
            @PathVariable String nomFichier) {

        Resource photo = photoStorageService.charger(nomFichier);

        // Déterminer le type MIME à partir de l'extension autorisée.
        MediaType type;

        if (nomFichier.toLowerCase().endsWith(".png")) {
            type = MediaType.IMAGE_PNG;
        } else if (nomFichier.toLowerCase().endsWith(".webp")) {
            type = MediaType.parseMediaType("image/webp");
        } else {
            type = MediaType.IMAGE_JPEG;
        }

        return ResponseEntity.ok()
                .contentType(type)
                .header(
                        HttpHeaders.CONTENT_DISPOSITION,
                        "inline; filename=\"" + nomFichier + "\""
                )
                .header("X-Content-Type-Options", "nosniff")
                .cacheControl(CacheControl.noCache())
                .body(photo);
    }
}

