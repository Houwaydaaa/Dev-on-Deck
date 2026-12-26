
package com.devondeck.service;

import java.time.LocalDate;
import java.util.List;

import org.springframework.security.access.AccessDeniedException;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.devondeck.dto.OffreEmploiRequest;
import com.devondeck.dto.OffreEmploiResponse;
import com.devondeck.dto.PageOffresResponse;
import com.devondeck.dto.OffreDashboardResponse;
import com.devondeck.entity.OffreEmploi;
import com.devondeck.entity.Organisation;
import com.devondeck.exception.RessourceIntrouvableException;
import com.devondeck.repository.OffreEmploiRepository;
import com.devondeck.repository.OrganisationRepository;
import com.devondeck.repository.CandidatureRepository;

@Service
public class OffreEmploiService {

    private static final int TAILLE_MAX = 50;

    private final OffreEmploiRepository repository;
    private final OrganisationRepository organisationRepository;
    private final CandidatureRepository candidatureRepository;

    public OffreEmploiService(
            OffreEmploiRepository repository,
            OrganisationRepository organisationRepository,
            CandidatureRepository candidatureRepository) {

        this.repository = repository;
        this.organisationRepository = organisationRepository;
        this.candidatureRepository = candidatureRepository;
    }

    // Lister toutes les offres avec pagination
    @Transactional(readOnly = true)
    public PageOffresResponse lister(int page, int size) {

        int pageValide = Math.max(page, 0);
        int tailleValide = Math.min(Math.max(size, 1), TAILLE_MAX);

        Page<OffreEmploi> resultat = repository.findAll(
                PageRequest.of(
                        pageValide,
                        tailleValide,
                        Sort.by(Sort.Direction.DESC, "datePublication", "id")
                )
        );

        return convertirPage(resultat);
    }

    // Rechercher les offres par mot-clé et compétence
    @Transactional(readOnly = true)
    public PageOffresResponse rechercher(
            String motCle,
            String competence,
            int page,
            int size) {

        int pageValide = Math.max(page, 0);
        int tailleValide = Math.min(Math.max(size, 1), TAILLE_MAX);

        String motCleValide = (motCle == null || motCle.isBlank())
                ? null : motCle.trim();

        String competenceValide = (competence == null || competence.isBlank())
                ? null : competence.trim();

        Page<OffreEmploi> resultat = repository.rechercherAvecFiltres(
                motCleValide,
                competenceValide,
                PageRequest.of(
                        pageValide,
                        tailleValide,
                        Sort.by(Sort.Direction.DESC, "datePublication", "id")
                )
        );

        return convertirPage(resultat);
    }

    // Consulter une offre par son identifiant
    @Transactional(readOnly = true)
    public OffreEmploiResponse lire(Long id) {

        return repository.findById(id)
                .map(OffreEmploiResponse::de)
                .orElseThrow(() ->
                        new RessourceIntrouvableException("Offre introuvable."));
    }

    // Créer une offre
    @Transactional
    public OffreEmploiResponse creer(
            OffreEmploiRequest demande,
            String email) {

        Organisation organisation = organisationRepository.findByEmail(email)
                .orElseThrow(() ->
                        new RessourceIntrouvableException("Organisation introuvable."));

        OffreEmploi offre = new OffreEmploi();

        offre.setOrganisation(organisation);
        offre.setEntreprise(organisation.getNomOrganisation());

        // Utiliser le lieu saisi dans le formulaire
        offre.setLieu(demande.lieu());

        offre.setTitre(demande.titre());
        offre.setDescriptionCourte(demande.descriptionCourte());
        offre.setDescriptionEntreprise(demande.descriptionEntreprise());
        offre.setTypeContrat(demande.typeContrat());
        offre.setModeTravail(demande.modeTravail());
        offre.setExperience(demande.experience());
        offre.setDuree(demande.duree());
        offre.setSalaire(demande.salaire());
        offre.setDatePublication(LocalDate.now());
        offre.setDateLimite(demande.dateLimite());
        offre.setStatut("OUVERTE");
        offre.setDescriptionDetaillee(demande.descriptionDetaillee());
        offre.setMissions(demande.missions());
        offre.setProfilRecherche(demande.profilRecherche());
        offre.setCompetences(demande.competences());
        offre.setAvantages(demande.avantages());

        OffreEmploi nouvelleOffre = repository.save(offre);

        return OffreEmploiResponse.de(nouvelleOffre);
    }

    // Lister les offres de l'organisation connectée
    @Transactional(readOnly = true)
    public PageOffresResponse listerMesOffres(
            String email,
            int page,
            int size) {

        Organisation organisation = organisationRepository.findByEmail(email)
                .orElseThrow(() ->
                        new RessourceIntrouvableException("Organisation introuvable."));

        int pageValide = Math.max(page, 0);
        int tailleValide = Math.min(Math.max(size, 1), TAILLE_MAX);

        Page<OffreEmploi> resultat = repository.findByOrganisation_Id(
                organisation.getId(),
                PageRequest.of(
                        pageValide,
                        tailleValide,
                        Sort.by(Sort.Direction.DESC, "datePublication", "id")
                )
        );

        return convertirPage(resultat);
    }

    // Lister les offres de l'organisation avec le nombre de candidatures
    @Transactional(readOnly = true)
    public List<OffreDashboardResponse> listerMesOffresDashboard(String email) {

        Organisation organisation = organisationRepository.findByEmail(email)
                .orElseThrow(() ->
                        new RessourceIntrouvableException("Organisation introuvable."));

        List<OffreEmploi> offres = repository.findByOrganisation_Id(
                organisation.getId(),
                PageRequest.of(
                        0,
                        TAILLE_MAX,
                        Sort.by(Sort.Direction.DESC, "datePublication", "id")
                )
        ).getContent();

        return offres.stream()
                .map(offre -> OffreDashboardResponse.de(
                        offre,
                        candidatureRepository.countByOffreEmploi_Id(offre.getId())
                ))
                .toList();
    }

    // Modifier une offre
    @Transactional
    public OffreEmploiResponse modifier(
            Long id,
            OffreEmploiRequest demande,
            String email) {

        Organisation organisation = organisationRepository.findByEmail(email)
                .orElseThrow(() ->
                        new RessourceIntrouvableException("Organisation introuvable."));

        OffreEmploi offre = repository.findById(id)
                .orElseThrow(() ->
                        new RessourceIntrouvableException("Offre introuvable."));

        // Vérifier que l'offre appartient à l'organisation connectée
        if (!offre.getOrganisation().getId().equals(organisation.getId())) {
            throw new AccessDeniedException(
                    "Vous ne pouvez pas modifier cette offre.");
        }

        offre.setTitre(demande.titre());
        offre.setEntreprise(organisation.getNomOrganisation());

        // Conserver le lieu saisi lors de la modification
        offre.setLieu(demande.lieu());

        offre.setDescriptionCourte(demande.descriptionCourte());
        offre.setDescriptionEntreprise(demande.descriptionEntreprise());
        offre.setTypeContrat(demande.typeContrat());
        offre.setModeTravail(demande.modeTravail());
        offre.setExperience(demande.experience());
        offre.setDuree(demande.duree());
        offre.setSalaire(demande.salaire());
        offre.setDateLimite(demande.dateLimite());
        offre.setDescriptionDetaillee(demande.descriptionDetaillee());
        offre.setMissions(demande.missions());
        offre.setProfilRecherche(demande.profilRecherche());
        offre.setCompetences(demande.competences());
        offre.setAvantages(demande.avantages());

        // Ne pas modifier l'organisation, la date de publication ou le statut
        return OffreEmploiResponse.de(repository.save(offre));
    }

    // Supprimer une offre
    @Transactional
    public void supprimer(Long id, String email) {

        Organisation organisation = organisationRepository.findByEmail(email)
                .orElseThrow(() ->
                        new RessourceIntrouvableException("Organisation introuvable."));

        OffreEmploi offre = repository.findById(id)
                .orElseThrow(() ->
                        new RessourceIntrouvableException("Offre introuvable."));

        // Vérifier que l'offre appartient à l'organisation connectée
        if (!offre.getOrganisation().getId().equals(organisation.getId())) {
            throw new AccessDeniedException(
                    "Vous ne pouvez pas supprimer cette offre.");
        }

        // Vérifier si l'offre possède des candidatures
        long nombreCandidatures =
                candidatureRepository.countByOffreEmploi_Id(id);

        if (nombreCandidatures > 0) {

            // Conserver les candidatures et fermer l'offre
            offre.setStatut("FERMEE");
            repository.save(offre);

        } else {

            // Supprimer définitivement si aucune candidature
            repository.delete(offre);
        }
    }

    // Convertir une page d'offres en réponse API
    private PageOffresResponse convertirPage(Page<OffreEmploi> resultat) {

        return new PageOffresResponse(
                resultat.getContent().stream()
                        .map(OffreEmploiResponse::de)
                        .toList(),
                resultat.getNumber(),
                resultat.getSize(),
                resultat.getTotalElements(),
                resultat.getTotalPages(),
                resultat.isLast()
        );
    }
}
