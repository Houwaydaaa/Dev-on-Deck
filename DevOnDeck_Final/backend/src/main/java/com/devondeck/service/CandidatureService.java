 
package com.devondeck.service;

import java.time.LocalDate;
import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.devondeck.dto.CandidatureResponse;
import com.devondeck.dto.ProfilResponse;
import com.devondeck.entity.Candidature;
import com.devondeck.entity.Developpeur;
import com.devondeck.entity.OffreEmploi;
import com.devondeck.entity.Organisation;
import com.devondeck.exception.AccesRefuseException;
import com.devondeck.exception.ConflitException;
import com.devondeck.exception.RessourceIntrouvableException;
import com.devondeck.repository.CandidatureRepository;
import com.devondeck.repository.DeveloppeurRepository;
import com.devondeck.repository.OffreEmploiRepository;
import com.devondeck.repository.OrganisationRepository;

@Service
public class CandidatureService {

    private final CandidatureRepository candidatureRepository;
    private final DeveloppeurRepository developpeurRepository;
    private final OffreEmploiRepository offreEmploiRepository;
    private final OrganisationRepository organisationRepository;
    private final ProfilService profilService;
    private final NotificationService notificationService;

    public CandidatureService(
            CandidatureRepository candidatureRepository,
            DeveloppeurRepository developpeurRepository,
            OffreEmploiRepository offreEmploiRepository,
            OrganisationRepository organisationRepository,
            ProfilService profilService,
            NotificationService notificationService) {

        this.candidatureRepository = candidatureRepository;
        this.developpeurRepository = developpeurRepository;
        this.offreEmploiRepository = offreEmploiRepository;
        this.organisationRepository = organisationRepository;
        this.profilService = profilService;
        this.notificationService = notificationService;
    }

    // US-19 : Envoyer une candidature
    @Transactional
    public CandidatureResponse postuler(Long offreId, String email) {

        Developpeur developpeur = developpeurRepository.findByEmail(email)
                .orElseThrow(() ->
                        new RessourceIntrouvableException(
                                "Profil développeur introuvable."));

        OffreEmploi offre = offreEmploiRepository.findById(offreId)
                .orElseThrow(() ->
                        new RessourceIntrouvableException(
                                "Offre d'emploi introuvable."));

        if (!"OUVERTE".equalsIgnoreCase(offre.getStatut())) {
            throw new ConflitException(
                    "Cette offre n'accepte plus de candidatures.");
        }

        if (offre.getDateLimite() != null
                && offre.getDateLimite().isBefore(LocalDate.now())) {
            throw new ConflitException(
                    "La date limite de candidature est dépassée.");
        }

        boolean dejaPostule = candidatureRepository
                .existsByDeveloppeur_IdAndOffreEmploi_Id(
                        developpeur.getId(),
                        offre.getId());

        if (dejaPostule) {
            throw new ConflitException(
                    "Vous avez déjà postulé à cette offre.");
        }

        Candidature candidature = new Candidature();
        candidature.setDeveloppeur(developpeur);
        candidature.setOffreEmploi(offre);
        candidature.setStatut("EN_ATTENTE");

        Candidature nouvelleCandidature =
                candidatureRepository.save(candidature);

        // US-23 : Notification envoyée à l'organisation
        notificationService.creerPourEmail(
                offre.getOrganisation().getEmail(),
                "Nouvelle candidature",
                "Un développeur vient de postuler à votre offre : "
                        + offre.getTitre(),
                "NOUVELLE_CANDIDATURE"
        );

        return CandidatureResponse.de(nouvelleCandidature);
    }

    // US-20 : Récupérer les candidatures du développeur connecté
    @Transactional(readOnly = true)
    public List<CandidatureResponse> mesCandidatures(String email) {

        Developpeur developpeur = developpeurRepository.findByEmail(email)
                .orElseThrow(() ->
                        new RessourceIntrouvableException(
                                "Profil développeur introuvable."));

        return candidatureRepository
                .findByDeveloppeur_IdOrderByDateCandidatureDesc(
                        developpeur.getId())
                .stream()
                .map(CandidatureResponse::de)
                .toList();
    }

    // US-21 : Candidatures reçues pour une offre de l'organisation connectée
    @Transactional(readOnly = true)
    public List<CandidatureRecueResponse> candidaturesRecues(
            Long offreId,
            String email) {

        Organisation organisation = organisationRepository.findByEmail(email)
                .orElseThrow(() ->
                        new RessourceIntrouvableException(
                                "Organisation introuvable."));

        OffreEmploi offre = offreEmploiRepository.findById(offreId)
                .orElseThrow(() ->
                        new RessourceIntrouvableException(
                                "Offre d'emploi introuvable."));

        if (!offre.getOrganisation().getId().equals(organisation.getId())) {
            throw new AccesRefuseException(
                    "Vous ne pouvez pas consulter les candidatures de cette offre.");
        }

        return candidatureRepository
                .findByOffreEmploi_IdOrderByDateCandidatureDesc(offreId)
                .stream()
                .map(candidature -> {
                    ProfilResponse profil = profilService.lire(
                            candidature.getDeveloppeur().getEmail());

                    return new CandidatureRecueResponse(
                            candidature.getId(),
                            candidature.getDateCandidature(),
                            candidature.getStatut(),
                            profil
                    );
                })
                .toList();
    }

    public record CandidatureRecueResponse(
            Long id,
            java.time.LocalDateTime dateCandidature,
            String statut,
            ProfilResponse profil
    ) {
    }

    // US-22 : Accepter ou refuser une candidature
    // US-23 : Notifier le développeur du changement de statut
    @Transactional
    public CandidatureResponse changerStatut(
            Long candidatureId,
            String nouveauStatut,
            String email) {

        Organisation organisation = organisationRepository.findByEmail(email)
                .orElseThrow(() ->
                        new RessourceIntrouvableException(
                                "Organisation introuvable."));

        Candidature candidature = candidatureRepository.findById(candidatureId)
                .orElseThrow(() ->
                        new RessourceIntrouvableException(
                                "Candidature introuvable."));

        if (!candidature.getOffreEmploi()
                .getOrganisation().getId().equals(organisation.getId())) {
            throw new AccesRefuseException(
                    "Vous ne pouvez pas modifier cette candidature.");
        }

        if (nouveauStatut == null
                || (!"ACCEPTEE".equals(nouveauStatut)
                && !"REFUSEE".equals(nouveauStatut))) {
            throw new IllegalArgumentException(
                    "Le statut doit être ACCEPTEE ou REFUSEE.");
        }

        candidature.setStatut(nouveauStatut);

        Candidature candidatureModifiee =
                candidatureRepository.save(candidature);

        String titreNotification =
                "Mise à jour de votre candidature";

        String messageNotification;

        if ("ACCEPTEE".equals(nouveauStatut)) {
            messageNotification =
                    "Votre candidature pour l'offre « "
                            + candidature.getOffreEmploi().getTitre()
                            + " » a été acceptée.";
        } else {
            messageNotification =
                    "Votre candidature pour l'offre « "
                            + candidature.getOffreEmploi().getTitre()
                            + " » a été refusée.";
        }

        notificationService.creerPourEmail(
                candidature.getDeveloppeur().getEmail(),
                titreNotification,
                messageNotification,
                "STATUT_CANDIDATURE"
        );

        return CandidatureResponse.de(candidatureModifiee);
    }
}
