package com.devondeck.service;

import java.util.ArrayList;
import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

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

/**
 * Matching entre une offre et les profils développeurs (US-26 et US-27).
 * Les règles de calcul sont dans CalculateurMatching ; ce service lit les données
 * PostgreSQL et vérifie que l'offre appartient bien à l'organisation connectée.
 */
@Service
public class MatchingService {

    private final OffreEmploiRepository offreRepository;
    private final OrganisationRepository organisationRepository;
    private final ProfilMatchingRepository profilRepository;

    public MatchingService(OffreEmploiRepository offreRepository,
                           OrganisationRepository organisationRepository,
                           ProfilMatchingRepository profilRepository) {
        this.offreRepository = offreRepository;
        this.organisationRepository = organisationRepository;
        this.profilRepository = profilRepository;
    }

    /** US-26 : pourcentage de matching entre une offre et un profil développeur. */
    @Transactional(readOnly = true)
    public MatchingResponse calculer(String email, Long offreId, Long profilId) {
        OffreEmploi offre = offreDeLOrganisation(email, offreId);

        if (profilId == null) {
            throw new IllegalArgumentException("Le paramètre « developpeur » est obligatoire.");
        }
        ProfilDeveloppeur profil = profilRepository.findById(profilId)
                .orElseThrow(() -> new RessourceIntrouvableException("Profil développeur introuvable."));

        return construire(offre, profil);
    }

    /** US-27 : tous les profils développeurs, classés du meilleur au moins bon pourcentage. */
    @Transactional(readOnly = true)
    public ClassementMatchingResponse classer(String email, Long offreId) {
        OffreEmploi offre = offreDeLOrganisation(email, offreId);

        List<MatchingResponse> resultats = profilRepository.findAllAvecUtilisateur()
                .stream()
                .map(profil -> construire(offre, profil))
                .toList();

        List<MatchingResponse> classement = CalculateurMatching.classer(resultats);
        List<String> requises = competencesRequises(offre);

        return new ClassementMatchingResponse(
                offre.getId(),
                offre.getTitre(),
                requises,
                !requises.isEmpty(),
                classement.size(),
                classement
        );
    }

    // ---------------------------------------------------------------------

    /** Vérifie que l'utilisateur connecté est une organisation et qu'elle possède l'offre. */
    private OffreEmploi offreDeLOrganisation(String email, Long offreId) {
        if (offreId == null) {
            throw new IllegalArgumentException("Le paramètre « offre » est obligatoire.");
        }

        Organisation organisation = organisationRepository.findByEmail(email)
                .orElseThrow(() -> new AccesRefuseException(
                        "Seule une organisation peut utiliser le matching."));

        OffreEmploi offre = offreRepository.findById(offreId)
                .orElseThrow(() -> new RessourceIntrouvableException("Offre introuvable."));

        if (!offre.getOrganisation().getId().equals(organisation.getId())) {
            throw new AccesRefuseException("Cette offre n'appartient pas à votre organisation.");
        }
        return offre;
    }

    private static List<String> competencesRequises(OffreEmploi offre) {
        return CalculateurMatching.sansDoublons(CalculateurMatching.decouper(offre.getCompetences()));
    }

    private static MatchingResponse construire(OffreEmploi offre, ProfilDeveloppeur profil) {
        List<String> competencesProfil = new ArrayList<>(
                CalculateurMatching.decouper(profil.getCompetencesPrincipales()));
        competencesProfil.addAll(CalculateurMatching.decouper(profil.getCompetencesSupplementaires()));

        CalculateurMatching.Resultat resultat = CalculateurMatching.calculer(
                CalculateurMatching.decouper(offre.getCompetences()), competencesProfil);

        return new MatchingResponse(
                offre.getId(),
                offre.getTitre(),
                profil.getId(),
                profil.getPrenom(),
                profil.getNom(),
                profil.getTitreProfessionnel(),
                profil.getVille(),
                resultat.pourcentage(),
                resultat.evaluable(),
                resultat.requises(),
                resultat.communes(),
                resultat.manquantes(),
                null
        );
    }
}
