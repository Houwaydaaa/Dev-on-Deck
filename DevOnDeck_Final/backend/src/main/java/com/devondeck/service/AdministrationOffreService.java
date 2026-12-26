package com.devondeck.service;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.devondeck.dto.OffreEmploiResponse;
import com.devondeck.dto.PageOffresResponse;
import com.devondeck.entity.OffreEmploi;
import com.devondeck.exception.RessourceIntrouvableException;
import com.devondeck.repository.CandidatureRepository;
import com.devondeck.repository.OffreEmploiRepository;

/**
 * Gestion des offres depuis l'espace administrateur.
 *
 * Ce service est indépendant du service des organisations :
 * l'administrateur peut gérer toutes les offres de la plateforme.
 */
@Service
public class AdministrationOffreService {

    private static final int TAILLE_MAX = 50;

    private final OffreEmploiRepository offreRepository;
    private final CandidatureRepository candidatureRepository;

    public AdministrationOffreService(
            OffreEmploiRepository offreRepository,
            CandidatureRepository candidatureRepository) {

        this.offreRepository = offreRepository;
        this.candidatureRepository = candidatureRepository;
    }

    /**
     * Récupère toutes les offres, y compris les offres fermées.
     */
    @Transactional(readOnly = true)
    public PageOffresResponse listerOffres(int page, int size) {

        int pageValide = Math.max(page, 0);
        int tailleValide = Math.min(Math.max(size, 1), TAILLE_MAX);

        Page<OffreEmploi> resultat = offreRepository.findAll(
                PageRequest.of(
                        pageValide,
                        tailleValide,
                        Sort.by(
                                Sort.Direction.DESC,
                                "datePublication",
                                "id"
                        )
                )
        );

        return new PageOffresResponse(
                resultat.getContent()
                        .stream()
                        .map(OffreEmploiResponse::de)
                        .toList(),
                resultat.getNumber(),
                resultat.getSize(),
                resultat.getTotalElements(),
                resultat.getTotalPages(),
                resultat.isLast()
        );
    }

    /**
     * Publie ou suspend une offre.
     *
     * OUVERTE = publiée.
     * FERMEE = suspendue.
     */
    @Transactional
    public OffreEmploiResponse modifierStatut(
            Long id,
            String nouveauStatut) {

        OffreEmploi offre = offreRepository.findById(id)
                .orElseThrow(() ->
                        new RessourceIntrouvableException(
                                "Offre introuvable."
                        )
                );

        if (nouveauStatut == null) {
            throw new IllegalArgumentException(
                    "Le statut est obligatoire."
            );
        }

        String statut = nouveauStatut.trim().toUpperCase();

        if (!statut.equals("OUVERTE") && !statut.equals("FERMEE")) {
            throw new IllegalArgumentException(
                    "Statut invalide. Utilisez OUVERTE ou FERMEE."
            );
        }

        offre.setStatut(statut);

        return OffreEmploiResponse.de(
                offreRepository.save(offre)
        );
    }

    /**
     * Supprime une offre.
     *
     * Si elle possède des candidatures, on la ferme pour
     * conserver l'historique et les candidatures associées.
     *
     * Sinon, elle est supprimée définitivement.
     */
    @Transactional
    public void supprimerOffre(Long id) {

        OffreEmploi offre = offreRepository.findById(id)
                .orElseThrow(() ->
                        new RessourceIntrouvableException(
                                "Offre introuvable."
                        )
                );

        long nombreCandidatures =
                candidatureRepository.countByOffreEmploi_Id(id);

        if (nombreCandidatures > 0) {

            offre.setStatut("FERMEE");
            offreRepository.save(offre);

        } else {

            offreRepository.delete(offre);
        }
    }
}