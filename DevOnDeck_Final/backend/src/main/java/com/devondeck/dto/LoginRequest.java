package com.devondeck.dto;

import jakarta.validation.constraints.NotBlank;

/** Corps JSON attendu par POST /api/auth/login. */
public record LoginRequest(
        @NotBlank(message = "L'adresse e-mail est obligatoire") String email,
        @NotBlank(message = "Le mot de passe est obligatoire") String password) {
}
