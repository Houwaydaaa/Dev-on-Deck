package com.devondeck.dto;

import java.util.List;

/**
 * Résultat du matching entre une offre et un profil développeur (US-26).
 * Le même objet sert pour le calcul d'un seul profil et pour chaque ligne du classement (US-27) :
 * le champ « rang » est vide pour un calcul unitaire.
 *
 * developpeurId = identifiant du profil développeur (le même que /api/developpeurs/{id}).
 */
public record MatchingResponse(
        Long offreId,
        String offreTitre,
        Long developpeurId,
        String prenom,
        String nom,
        String titreProfessionnel,
        String ville,
        int pourcentage,
        boolean evaluable,
        List<String> competencesRequises,
        List<String> competencesCommunes,
        List<String> competencesManquantes,
        Integer rang
) {

    /** Même résultat avec un rang (utilisé par le classement). */
    public MatchingResponse avecRang(Integer nouveauRang) {
        return new MatchingResponse(offreId, offreTitre, developpeurId, prenom, nom,
                titreProfessionnel, ville, pourcentage, evaluable,
                competencesRequises, competencesCommunes, competencesManquantes, nouveauRang);
    }
}
