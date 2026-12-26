package com.devondeck.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;

/**
 * Données utilisées par une organisation pour répondre
 * à une candidature.
 */
public record ChangerStatutCandidatureRequest(

        @NotBlank(message = "Le statut est obligatoire.")
        @Pattern(
                regexp = "ACCEPTEE|REFUSEE",
                message = "Le statut doit être ACCEPTEE ou REFUSEE."
        )
        String statut
) {}