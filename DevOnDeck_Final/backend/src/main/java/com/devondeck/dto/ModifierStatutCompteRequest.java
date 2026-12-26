package com.devondeck.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;

/**
 * Données reçues lorsqu'un administrateur active
 * ou suspend un compte.
 */
public record ModifierStatutCompteRequest(

        // Le statut est obligatoire et doit être une valeur autorisée.
        @NotBlank(message = "Le statut est obligatoire.")
        @Pattern(
                regexp = "(?i)ACTIF|SUSPENDU",
                message = "Statut invalide. Utilisez ACTIF ou SUSPENDU."
        )
        String status

) {
}