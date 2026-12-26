package com.devondeck.dto;

import java.time.LocalDateTime;

/**
 * Informations visibles dans la page Gestion des comptes.
 *
 * Important : on ne renvoie jamais le mot de passe haché
 * ni directement l'entité Utilisateur.
 */
public record CompteAdministrateurResponse(
        Long id,
        String name,
        String email,
        String role,
        String status,
        LocalDateTime joinedAt,
        String location
) {
}