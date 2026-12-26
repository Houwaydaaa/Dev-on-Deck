package com.devondeck.dto;

import jakarta.validation.constraints.*;

public record EnvoyerNotificationRequest(
        @NotNull @Positive Long destinataireId,
        @NotBlank @Size(max = 400) String message
) {}
