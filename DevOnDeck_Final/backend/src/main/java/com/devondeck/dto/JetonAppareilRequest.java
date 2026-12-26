
package com.devondeck.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record JetonAppareilRequest(

    @NotBlank
    @Size(max = 500)
    String token,

    @Size(max = 30)
    String plateforme

) {}
