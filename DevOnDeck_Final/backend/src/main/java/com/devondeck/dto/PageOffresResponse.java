package com.devondeck.dto;

import java.util.List;

/** Une page d'offres : mêmes champs que la pagination Spring Data attendue par les clients. */
public record PageOffresResponse(
        List<OffreEmploiResponse> content,
        int number,
        int size,
        long totalElements,
        int totalPages,
        boolean last) {
}
