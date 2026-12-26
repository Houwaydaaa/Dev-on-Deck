package com.devondeck;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.util.List;
import java.util.Optional;

import org.junit.jupiter.api.Test;

import com.devondeck.dto.ClassementMatchingResponse;
import com.devondeck.dto.MatchingResponse;
import com.devondeck.entity.OffreEmploi;
import com.devondeck.entity.Organisation;
import com.devondeck.entity.ProfilDeveloppeur;
import com.devondeck.exception.AccesRefuseException;
import com.devondeck.exception.RessourceIntrouvableException;
import com.devondeck.repository.OffreEmploiRepository;
import com.devondeck.repository.OrganisationRepository;
import com.devondeck.repository.ProfilMatchingRepository;
import com.devondeck.service.MatchingService;

/** Tests du service : règles d'accès (organisation propriétaire) et lecture des données. */
class MatchingServiceTest {

    private static final String EMAIL = "org@example.org";

    private final OffreEmploiRepository offres = mock(OffreEmploiRepository.class);
    private final OrganisationRepository organisations = mock(OrganisationRepository.class);
    private final ProfilMatchingRepository profils = mock(ProfilMatchingRepository.class);
    private final MatchingService service = new MatchingService(offres, organisations, profils);

    private Organisation organisation(long id) {
        Organisation o = new Organisation();
        o.setId(id);
        o.setEmail(EMAIL);
        return o;
    }

    private OffreEmploi offre(long id, Organisation proprietaire, String competences) {
        OffreEmploi o = new OffreEmploi();
        o.setId(id);
        o.setTitre("Développeur full-stack");
        o.setOrganisation(proprietaire);
        o.setCompetences(competences);
        return o;
    }

    private ProfilDeveloppeur profil(long id, String nom, String principales, String supplementaires) {
        ProfilDeveloppeur p = new ProfilDeveloppeur();
        p.setId(id);
        p.setPrenom("Prénom" + id);
        p.setNom(nom);
        p.setTitreProfessionnel("Développeur");
        p.setVille("Bizerte");
        p.setCompetencesPrincipales(principales);
        p.setCompetencesSupplementaires(supplementaires);
        return p;
    }

    @Test
    void le_classement_utilise_les_competences_principales_et_supplementaires() {
        Organisation org = organisation(1);
        when(organisations.findByEmail(EMAIL)).thenReturn(Optional.of(org));
        when(offres.findById(10L)).thenReturn(Optional.of(offre(10, org, "Java\nReact\nSQL\nPython")));
        when(profils.findAllAvecUtilisateur()).thenReturn(List.of(
                profil(1, "Gharbi", "Java\nReact", null),
                profil(2, "Ben Ali", "Java\nSQL", "React\nPython"),
                profil(3, "Mansour", "PHP", null)));

        ClassementMatchingResponse classement = service.classer(EMAIL, 10L);

        assertEquals(3, classement.total());
        assertTrue(classement.evaluable());
        assertEquals(List.of(2L, 1L, 3L),
                classement.developpeurs().stream().map(MatchingResponse::developpeurId).toList());
        assertEquals(List.of(100, 50, 0),
                classement.developpeurs().stream().map(MatchingResponse::pourcentage).toList());
        assertEquals(1, classement.developpeurs().get(0).rang());
    }

    @Test
    void une_offre_d_une_autre_organisation_est_refusee() {
        when(organisations.findByEmail(EMAIL)).thenReturn(Optional.of(organisation(1)));
        when(offres.findById(10L)).thenReturn(Optional.of(offre(10, organisation(2), "Java")));

        assertThrows(AccesRefuseException.class, () -> service.classer(EMAIL, 10L));
        assertThrows(AccesRefuseException.class, () -> service.calculer(EMAIL, 10L, 1L));
        verify(profils, never()).findAllAvecUtilisateur();
    }

    @Test
    void un_compte_qui_n_est_pas_une_organisation_est_refuse() {
        when(organisations.findByEmail(EMAIL)).thenReturn(Optional.empty());
        assertThrows(AccesRefuseException.class, () -> service.classer(EMAIL, 10L));
    }

    @Test
    void une_offre_inconnue_donne_une_erreur_introuvable() {
        when(organisations.findByEmail(EMAIL)).thenReturn(Optional.of(organisation(1)));
        when(offres.findById(99L)).thenReturn(Optional.empty());
        assertThrows(RessourceIntrouvableException.class, () -> service.classer(EMAIL, 99L));
    }

    @Test
    void les_parametres_obligatoires_sont_verifies() {
        assertThrows(IllegalArgumentException.class, () -> service.classer(EMAIL, null));

        Organisation org = organisation(1);
        when(organisations.findByEmail(EMAIL)).thenReturn(Optional.of(org));
        when(offres.findById(10L)).thenReturn(Optional.of(offre(10, org, "Java")));
        assertThrows(IllegalArgumentException.class, () -> service.calculer(EMAIL, 10L, null));
    }

    @Test
    void le_calcul_unitaire_donne_les_competences_communes_et_manquantes() {
        Organisation org = organisation(1);
        when(organisations.findByEmail(EMAIL)).thenReturn(Optional.of(org));
        when(offres.findById(10L)).thenReturn(Optional.of(offre(10, org, "Java, React, SQL")));
        when(profils.findById(5L)).thenReturn(Optional.of(profil(5, "Gharbi", "java", "REACT")));

        MatchingResponse r = service.calculer(EMAIL, 10L, 5L);

        assertEquals(67, r.pourcentage());
        assertEquals(List.of("Java", "React"), r.competencesCommunes());
        assertEquals(List.of("SQL"), r.competencesManquantes());
        assertEquals(5L, r.developpeurId());
    }

    @Test
    void un_profil_inconnu_donne_une_erreur_introuvable() {
        Organisation org = organisation(1);
        when(organisations.findByEmail(EMAIL)).thenReturn(Optional.of(org));
        when(offres.findById(10L)).thenReturn(Optional.of(offre(10, org, "Java")));
        when(profils.findById(404L)).thenReturn(Optional.empty());
        assertThrows(RessourceIntrouvableException.class, () -> service.calculer(EMAIL, 10L, 404L));
    }

    @Test
    void une_offre_sans_competence_n_est_pas_evaluable() {
        Organisation org = organisation(1);
        when(organisations.findByEmail(EMAIL)).thenReturn(Optional.of(org));
        when(offres.findById(10L)).thenReturn(Optional.of(offre(10, org, null)));
        when(profils.findAllAvecUtilisateur()).thenReturn(List.of(profil(1, "Gharbi", "Java", null)));

        ClassementMatchingResponse classement = service.classer(EMAIL, 10L);

        assertFalse(classement.evaluable());
        assertEquals(0, classement.developpeurs().get(0).pourcentage());
    }

    @Test
    void sans_profil_le_classement_est_vide() {
        Organisation org = organisation(1);
        when(organisations.findByEmail(EMAIL)).thenReturn(Optional.of(org));
        when(offres.findById(10L)).thenReturn(Optional.of(offre(10, org, "Java")));
        when(profils.findAllAvecUtilisateur()).thenReturn(List.of());

        ClassementMatchingResponse classement = service.classer(EMAIL, 10L);

        assertEquals(0, classement.total());
        assertTrue(classement.developpeurs().isEmpty());
    }
}
