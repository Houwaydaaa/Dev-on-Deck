package com.devondeck.dto;

import java.util.List;

/**
 * DTO public contenant uniquement les informations
 * autorisées dans la liste des développeurs.
 */
public record DeveloppeurPublicResponse(
        Long id,
        String prenom,
        String nom,
        String titreProfessionnel,
        String ville,
        List<String> competencesPrincipales
) {
}