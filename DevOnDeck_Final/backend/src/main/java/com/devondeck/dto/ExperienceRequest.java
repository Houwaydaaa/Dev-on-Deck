
package com.devondeck.dto;

import java.time.LocalDate;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record ExperienceRequest(

    @NotBlank(message = "Le poste est obligatoire")
    @Size(max = 120)
    String poste,

    @NotBlank(message = "L'entreprise est obligatoire")
    @Size(max = 120)
    String entreprise,

    @Size(max = 60)
    String typeContrat,

    @NotNull(message = "La date de début est obligatoire")
    LocalDate dateDebut,

    LocalDate dateFin,

    boolean posteActuel,

    String description
) {
}
