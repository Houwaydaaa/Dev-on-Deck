package com.devondeck.dto;

import com.devondeck.entity.Role;

/**
 * Données utilisateur renvoyées aux clients web et mobile.
 * Ne contient volontairement jamais le mot de passe (ni son hash).
 *
 * @param fullName    nom complet (ou nom de l'organisation)
 * @param displayName nom court affiché dans l'en-tête (prénom ou nom de l'organisation)
 */
public record AuthResponse(
        Long id,
        String fullName,
        String displayName,
        String email,
        Role role,
        String prenom,
        String nom,
        String ville) {
}
