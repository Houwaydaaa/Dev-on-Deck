package com.devondeck;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.List;

import org.junit.jupiter.api.Test;

import com.devondeck.dto.MatchingResponse;
import com.devondeck.service.CalculateurMatching;
import com.devondeck.service.CalculateurMatching.Resultat;

/** Tests unitaires du calcul de matching (US-26 T06) et du classement (US-27 T06). */
class MatchingCalculatorTest {

    private static final List<String> OFFRE = List.of("Java", "React", "SQL", "Python");

    // ---------- US-26 : pourcentage sur plusieurs jeux de données ----------

    @Test
    void toutes_les_competences_requises_donnent_100_pour_cent() {
        Resultat r = CalculateurMatching.calculer(OFFRE, List.of("Java", "React", "SQL", "Python", "Docker"));
        assertEquals(100, r.pourcentage());
        assertEquals(List.of("Java", "React", "SQL", "Python"), r.communes());
        assertTrue(r.manquantes().isEmpty());
    }

    @Test
    void la_moitie_des_competences_donne_50_pour_cent() {
        Resultat r = CalculateurMatching.calculer(OFFRE, List.of("Java", "React"));
        assertEquals(50, r.pourcentage());
        assertEquals(List.of("Java", "React"), r.communes());
        assertEquals(List.of("SQL", "Python"), r.manquantes());
    }

    @Test
    void aucune_competence_commune_donne_0_pour_cent() {
        Resultat r = CalculateurMatching.calculer(OFFRE, List.of("PHP", "Ruby"));
        assertEquals(0, r.pourcentage());
        assertTrue(r.evaluable());
        assertEquals(OFFRE, r.manquantes());
    }

    @Test
    void trois_competences_sur_quatre_donnent_75_pour_cent() {
        assertEquals(75, CalculateurMatching.calculer(OFFRE, List.of("Java", "SQL", "Python")).pourcentage());
    }

    @Test
    void le_pourcentage_est_arrondi_a_l_entier_le_plus_proche() {
        List<String> troisCompetences = List.of("Java", "React", "SQL");
        assertEquals(33, CalculateurMatching.calculer(troisCompetences, List.of("Java")).pourcentage());
        assertEquals(67, CalculateurMatching.calculer(troisCompetences, List.of("Java", "SQL")).pourcentage());

        List<String> sixCompetences = List.of("A", "B", "C", "D", "E", "F");
        assertEquals(17, CalculateurMatching.calculer(sixCompetences, List.of("A")).pourcentage());
        assertEquals(83, CalculateurMatching.calculer(sixCompetences, List.of("A", "B", "C", "D", "E")).pourcentage());
    }

    @Test
    void la_casse_les_accents_et_les_espaces_sont_ignores() {
        Resultat r = CalculateurMatching.calculer(
                List.of("JAVA", "Développement  Web", "Node.js"),
                List.of("  java ", "developpement web", "NODE.JS"));
        assertEquals(100, r.pourcentage());
        // Les compétences gardent l'écriture de l'offre (espaces multiples réduits).
        assertEquals(List.of("JAVA", "Développement Web", "Node.js"), r.communes());
    }

    @Test
    void les_doublons_ne_comptent_qu_une_fois() {
        // « Java », « java » et « JAVA » = 1 compétence requise : 1 sur 2 = 50 %.
        Resultat r = CalculateurMatching.calculer(
                List.of("Java", "java", "JAVA", "React"), List.of("Java", "Java"));
        assertEquals(50, r.pourcentage());
        assertEquals(List.of("Java", "React"), r.requises());
        assertEquals(List.of("Java"), r.communes());
    }

    @Test
    void une_offre_sans_competence_ne_provoque_pas_de_division_par_zero() {
        Resultat vide = CalculateurMatching.calculer(List.of(), List.of("Java"));
        assertEquals(0, vide.pourcentage());
        assertFalse(vide.evaluable());

        Resultat nulle = CalculateurMatching.calculer(null, List.of("Java"));
        assertEquals(0, nulle.pourcentage());
        assertFalse(nulle.evaluable());

        Resultat blanches = CalculateurMatching.calculer(List.of(" ", ""), List.of("Java"));
        assertFalse(blanches.evaluable());
    }

    @Test
    void un_profil_sans_competence_donne_0_pour_cent() {
        Resultat nul = CalculateurMatching.calculer(OFFRE, null);
        assertEquals(0, nul.pourcentage());
        assertEquals(OFFRE, nul.manquantes());

        Resultat vide = CalculateurMatching.calculer(OFFRE, List.of(" ", ""));
        assertEquals(0, vide.pourcentage());
    }

    @Test
    void les_valeurs_nulles_dans_les_listes_sont_ignorees() {
        List<String> avecNull = new java.util.ArrayList<>(List.of("Java"));
        avecNull.add(null);
        Resultat r = CalculateurMatching.calculer(avecNull, avecNull);
        assertEquals(100, r.pourcentage());
        assertEquals(List.of("Java"), r.requises());
    }

    @Test
    void les_symboles_des_langages_sont_conserves() {
        Resultat r = CalculateurMatching.calculer(List.of("C++", "C#", "HTML/CSS"), List.of("c++", "html/css"));
        assertEquals(67, r.pourcentage());
        assertEquals(List.of("C#"), r.manquantes());
    }

    // ---------- Préparation du texte ----------

    @Test
    void le_texte_est_decoupe_par_virgule_point_virgule_et_ligne() {
        assertEquals(List.of("Java", "React", "SQL", "Python"),
                CalculateurMatching.decouper("Java, React\nSQL;Python"));
        assertEquals(List.of("Java", "React"), CalculateurMatching.decouper("Java\r\n\r\n React ,, "));
        assertTrue(CalculateurMatching.decouper(null).isEmpty());
        assertTrue(CalculateurMatching.decouper("   ").isEmpty());
    }

    // ---------- US-27 : classement ----------

    private static MatchingResponse ligne(long id, String prenom, String nom, int pourcentage) {
        return new MatchingResponse(1L, "Offre", id, prenom, nom, "Développeur", "Tunis",
                pourcentage, true, List.of("Java"), List.of(), List.of(), null);
    }

    @Test
    void le_classement_est_trie_par_pourcentage_decroissant() {
        List<MatchingResponse> classement = CalculateurMatching.classer(List.of(
                ligne(1, "Amal", "Ben Ali", 40),
                ligne(2, "Bilel", "Trabelsi", 100),
                ligne(3, "Chaima", "Mansour", 75),
                ligne(4, "Dali", "Gharbi", 0)));

        assertEquals(List.of(2L, 3L, 1L, 4L), classement.stream().map(MatchingResponse::developpeurId).toList());
        assertEquals(List.of(1, 2, 3, 4), classement.stream().map(MatchingResponse::rang).toList());
    }

    @Test
    void les_egalites_partagent_le_meme_rang_puis_le_rang_saute() {
        List<MatchingResponse> classement = CalculateurMatching.classer(List.of(
                ligne(1, "Amal", "Zouari", 80),
                ligne(2, "Bilel", "Ben Salah", 80),
                ligne(3, "Chaima", "Mansour", 50),
                ligne(4, "Dali", "Gharbi", 80)));

        // Trois développeurs à 80 % : rang 1 pour tous, le suivant est 4e.
        assertEquals(List.of(1, 1, 1, 4), classement.stream().map(MatchingResponse::rang).toList());
    }

    @Test
    void en_cas_d_egalite_l_ordre_alphabetique_du_nom_est_utilise() {
        List<MatchingResponse> classement = CalculateurMatching.classer(List.of(
                ligne(1, "Amal", "Zouari", 60),
                ligne(2, "Bilel", "ben salah", 60),
                ligne(3, "Chaima", "Gharbi", 60)));

        assertEquals(List.of("ben salah", "Gharbi", "Zouari"),
                classement.stream().map(MatchingResponse::nom).toList());
    }

    @Test
    void le_classement_ne_depend_pas_de_l_ordre_d_entree() {
        List<MatchingResponse> a = List.of(ligne(1, "A", "A", 10), ligne(2, "B", "B", 90), ligne(3, "C", "C", 90));
        List<MatchingResponse> b = List.of(a.get(2), a.get(0), a.get(1));
        assertEquals(CalculateurMatching.classer(a), CalculateurMatching.classer(b));
    }

    @Test
    void un_classement_vide_reste_vide() {
        assertTrue(CalculateurMatching.classer(List.of()).isEmpty());
    }

    @Test
    void les_noms_manquants_ne_provoquent_pas_d_erreur() {
        List<MatchingResponse> classement = CalculateurMatching.classer(List.of(
                ligne(2, null, null, 50), ligne(1, null, null, 50)));
        assertEquals(List.of(1L, 2L), classement.stream().map(MatchingResponse::developpeurId).toList());
    }
}
