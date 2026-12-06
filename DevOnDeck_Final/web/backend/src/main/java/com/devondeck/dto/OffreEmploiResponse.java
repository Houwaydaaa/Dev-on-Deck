package com.devondeck.dto;

import java.time.format.DateTimeFormatter;
import java.util.Arrays;
import java.util.List;

import com.devondeck.entity.OffreEmploi;

/**
 * Offre telle que la lisent le web et le mobile. Les noms des champs (title, company, contractType…)
 * sont ceux utilisés par les deux clients depuis la première version de la rubrique « offres ».
 */
public record OffreEmploiResponse(
        Long id,
        String title,
        String description,
        String details,
        String company,
        String companyDescription,
        String location,
        String contractType,
        String workMode,
        String duration,
        String experience,
        String salary,
        String status,
        String publishedDate,
        String deadline,
        List<String> skills,
        List<String> missions,
        List<String> profile,
        List<String> advantages) {

    private static final DateTimeFormatter FORMAT_DATE = DateTimeFormatter.ofPattern("dd/MM/yyyy");

    public static OffreEmploiResponse de(OffreEmploi o) {
        return new OffreEmploiResponse(
                o.getId(),
                o.getTitre(),
                o.getDescriptionCourte(),
                o.getDescriptionDetaillee(),
                o.getEntreprise(),
                o.getDescriptionEntreprise(),
                o.getLieu(),
                o.getTypeContrat(),
                o.getModeTravail(),
                o.getDuree(),
                o.getExperience(),
                o.getSalaire(),
                o.getStatut(),
                o.getDatePublication() == null ? null : o.getDatePublication().format(FORMAT_DATE),
                o.getDateLimite() == null ? null : o.getDateLimite().format(FORMAT_DATE),
                lignes(o.getCompetences()),
                lignes(o.getMissions()),
                lignes(o.getProfilRecherche()),
                lignes(o.getAvantages()));
    }

    /** Une valeur par ligne -> liste (lignes vides ignorées). */
    static List<String> lignes(String texte) {
        if (texte == null || texte.isBlank()) return List.of();
        return Arrays.stream(texte.split("\\R"))
                .map(String::trim)
                .filter(s -> !s.isEmpty())
                .toList();
    }
}
