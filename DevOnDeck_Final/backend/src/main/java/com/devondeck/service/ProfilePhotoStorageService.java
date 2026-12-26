
package com.devondeck.service;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.UUID;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

/**
 * Gestion des photos de profil des développeurs.
 *
 * Les images sont enregistrées sur le disque du serveur.
 * Seul le chemin de l'image sera conservé dans PostgreSQL.
 */
@Service
public class ProfilePhotoStorageService {

    private static final long TAILLE_MAX = 5 * 1024 * 1024;

    private final Path dossierPhotos;

    public ProfilePhotoStorageService(
            @Value("${app.upload.profile-photos-dir:uploads/profile-photos}")
            String dossier) {

        this.dossierPhotos = Paths.get(dossier)
                .toAbsolutePath()
                .normalize();
    }

    /**
     * Enregistre une nouvelle photo et retourne son URL publique.
     */
    public String enregistrer(MultipartFile photo) {

        if (photo == null || photo.isEmpty()) {
            throw new IllegalArgumentException("Aucune photo sélectionnée.");
        }

        if (photo.getSize() > TAILLE_MAX) {
            throw new IllegalArgumentException(
                    "La photo ne doit pas dépasser 5 Mo."
            );
        }

        String type = photo.getContentType();

        String extension;

        if ("image/jpeg".equalsIgnoreCase(type)) {
            extension = ".jpg";
        } else if ("image/png".equalsIgnoreCase(type)) {
            extension = ".png";
        } else if ("image/webp".equalsIgnoreCase(type)) {
            extension = ".webp";
        } else {
            throw new IllegalArgumentException(
                    "Format non autorisé. Utilisez JPG, PNG ou WebP."
            );
        }

        // Nom unique pour éviter les collisions et ne pas utiliser
        // directement le nom de fichier fourni par l'utilisateur.
        String nomFichier = UUID.randomUUID() + extension;

        try {
            Files.createDirectories(dossierPhotos);

            Path destination = dossierPhotos.resolve(nomFichier)
                    .normalize();

            if (!destination.startsWith(dossierPhotos)) {
                throw new IllegalArgumentException("Chemin de fichier invalide.");
            }

            Files.copy(
                    photo.getInputStream(),
                    destination,
                    StandardCopyOption.REPLACE_EXISTING
            );

            return "/media/profile-photos/" + nomFichier;

        } catch (IOException e) {
            throw new IllegalStateException(
                    "Impossible d'enregistrer la photo.",
                    e
            );
        }
    }

    /**
     * Récupère une photo à partir de son nom de fichier.
     */
    public Resource charger(String nomFichier) {

        // Accepter uniquement les noms de fichiers générés par le service.
        if (nomFichier == null
                || !nomFichier.matches(
                        "[a-fA-F0-9-]{36}\\.(jpg|png|webp)"
                )) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND);
        }

        try {
            Path fichier = dossierPhotos.resolve(nomFichier)
                    .normalize();

            if (!fichier.startsWith(dossierPhotos)
                    || !Files.exists(fichier)
                    || !Files.isRegularFile(fichier)) {
                throw new ResponseStatusException(HttpStatus.NOT_FOUND);
            }

            Resource resource = new UrlResource(fichier.toUri());

            if (!resource.exists() || !resource.isReadable()) {
                throw new ResponseStatusException(HttpStatus.NOT_FOUND);
            }

            return resource;

        } catch (IOException e) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND);
        }
    }

    /**
     * Supprime une ancienne photo à partir de son URL enregistrée.
     */
    public void supprimer(String photoUrl) {

        if (photoUrl == null || photoUrl.isBlank()) {
            return;
        }

        String nomFichier = photoUrl.substring(
                photoUrl.lastIndexOf('/') + 1
        );

        if (!nomFichier.matches(
                "[a-fA-F0-9-]{36}\\.(jpg|png|webp)"
        )) {
            return;
        }

        try {
            Path fichier = dossierPhotos.resolve(nomFichier)
                    .normalize();

            if (fichier.startsWith(dossierPhotos)) {
                Files.deleteIfExists(fichier);
            }

        } catch (IOException e) {
            throw new IllegalStateException(
                    "Impossible de supprimer l'ancienne photo.",
                    e
            );
        }
    }
}
