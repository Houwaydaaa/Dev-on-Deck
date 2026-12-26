package com.devondeck.service;

import java.text.Normalizer;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

import com.devondeck.dto.MatchingResponse;

/**
 * Calcul du matching profil / offre (US-26 et US-27).
 *
 * Formule :  pourcentage = compétences communes / compétences requises x 100
 *
 * Cette classe ne dépend ni de Spring ni de la base de données : elle ne contient que des
 * règles de calcul, ce qui permet de la tester simplement avec plusieurs jeux de données.
 */
public final class CalculateurMatching {

    private CalculateurMatching() {
    }

    /** Résultat du calcul pour un développeur (les compétences gardent leur écriture d'origine). */
    public record Resultat(
            int pourcentage,
            boolean evaluable,
            List<String> requises,
            List<String> communes,
            List<String> manquantes) {
    }

    // ---------------------------------------------------------------------
    // Préparation des compétences
    // ---------------------------------------------------------------------

    /** Découpe un texte « Java, React\nSQL » en liste de compétences (virgule, point-virgule, ligne). */
    public static List<String> decouper(String texte) {
        List<String> liste = new ArrayList<>();
        if (texte == null || texte.isBlank()) {
            return liste;
        }
        for (String morceau : texte.split("[\\r\\n,;]+")) {
            if (!morceau.isBlank()) {
                liste.add(morceau.trim());
            }
        }
        return liste;
    }

    /** Clé de comparaison : sans majuscules, sans accents, espaces multiples réduits. */
    public static String normaliser(String competence) {
        if (competence == null) {
            return "";
        }
        String sansAccents = Normalizer.normalize(competence, Normalizer.Form.NFD)
                .replaceAll("\\p{M}", "");
        return sansAccents.trim().replaceAll("\\s+", " ").toLowerCase(Locale.ROOT);
    }

    /** Supprime les valeurs vides et les doublons (« Java » et « java » comptent pour une seule). */
    public static List<String> sansDoublons(List<String> competences) {
        Map<String, String> uniques = new LinkedHashMap<>();
        if (competences != null) {
            for (String competence : competences) {
                String cle = normaliser(competence);
                if (!cle.isEmpty()) {
                    uniques.putIfAbsent(cle, competence.trim().replaceAll("\\s+", " "));
                }
            }
        }
        return new ArrayList<>(uniques.values());
    }

    // ---------------------------------------------------------------------
    // Calcul du pourcentage (US-26)
    // ---------------------------------------------------------------------

    public static Resultat calculer(List<String> requises, List<String> competencesDeveloppeur) {
        List<String> requisesUniques = sansDoublons(requises);

        // Offre sans compétence : on évite la division par zéro, le matching n'est pas évaluable.
        if (requisesUniques.isEmpty()) {
            return new Resultat(0, false, List.of(), List.of(), List.of());
        }

        Set<String> possedees = new HashSet<>();
        if (competencesDeveloppeur != null) {
            for (String competence : competencesDeveloppeur) {
                String cle = normaliser(competence);
                if (!cle.isEmpty()) {
                    possedees.add(cle);
                }
            }
        }

        List<String> communes = new ArrayList<>();
        List<String> manquantes = new ArrayList<>();
        for (String requise : requisesUniques) {
            if (possedees.contains(normaliser(requise))) {
                communes.add(requise);
            } else {
                manquantes.add(requise);
            }
        }

        int pourcentage = (int) Math.round(communes.size() * 100.0 / requisesUniques.size());
        return new Resultat(pourcentage, true, requisesUniques, communes, manquantes);
    }

    // ---------------------------------------------------------------------
    // Classement (US-27)
    // ---------------------------------------------------------------------

    /**
     * Trie du meilleur pourcentage au moins bon et donne un rang à chaque développeur.
     * En cas d'égalité de pourcentage : même rang (ex aequo), puis ordre alphabétique du nom
     * pour que l'affichage reste toujours le même.
     */
    public static List<MatchingResponse> classer(List<MatchingResponse> resultats) {
        Comparator<MatchingResponse> ordre = Comparator
                .comparingInt(MatchingResponse::pourcentage).reversed()
                .thenComparing(r -> texte(r.nom()), String.CASE_INSENSITIVE_ORDER)
                .thenComparing(r -> texte(r.prenom()), String.CASE_INSENSITIVE_ORDER)
                .thenComparing(MatchingResponse::developpeurId, Comparator.nullsLast(Comparator.naturalOrder()));

        List<MatchingResponse> tries = new ArrayList<>(resultats);
        tries.sort(ordre);

        List<MatchingResponse> classement = new ArrayList<>();
        int rang = 0;
        for (int i = 0; i < tries.size(); i++) {
            MatchingResponse courant = tries.get(i);
            boolean egaliteAvecPrecedent = i > 0
                    && courant.pourcentage() == tries.get(i - 1).pourcentage();
            if (!egaliteAvecPrecedent) {
                rang = i + 1;
            }
            classement.add(courant.avecRang(rang));
        }
        return classement;
    }

    private static String texte(String valeur) {
        return valeur == null ? "" : valeur;
    }
}
