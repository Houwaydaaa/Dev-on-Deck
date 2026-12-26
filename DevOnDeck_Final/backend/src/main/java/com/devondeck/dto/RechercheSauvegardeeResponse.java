
package com.devondeck.dto;

import java.time.LocalDateTime;

public record RechercheSauvegardeeResponse(
        Long id,
        String nom,
        String motCle,
        String competence,
        LocalDateTime dateCreation
) {
}
