package com.devondeck.dto;

import jakarta.validation.constraints.*;

public record MessageRequest(
        @NotNull @Positive Long destinataireId,
        @NotBlank(message = "Le message est obligatoire.")
        @Size(max = 2000, message = "Le message est limité à 2000 caractères.")
        String contenu
) {}
