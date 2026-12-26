
package com.devondeck.service;

import java.util.List;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import com.devondeck.dto.RechercheSauvegardeeRequest;
import com.devondeck.dto.RechercheSauvegardeeResponse;
import com.devondeck.dto.PageOffresResponse;
import com.devondeck.entity.Developpeur;
import com.devondeck.entity.RechercheSauvegardee;
import com.devondeck.repository.DeveloppeurRepository;
import com.devondeck.repository.RechercheSauvegardeeRepository;

@Service
public class RechercheSauvegardeeService {

    private final RechercheSauvegardeeRepository repository;
    private final DeveloppeurRepository developpeurRepository;
    private final OffreEmploiService offreEmploiService;

    public RechercheSauvegardeeService(
            RechercheSauvegardeeRepository repository,
            DeveloppeurRepository developpeurRepository,
            OffreEmploiService offreEmploiService) {

        this.repository = repository;
        this.developpeurRepository = developpeurRepository;
        this.offreEmploiService = offreEmploiService;
    }

    // Enregistrer une recherche
    @Transactional
    public RechercheSauvegardeeResponse creer(
            RechercheSauvegardeeRequest demande,
            String email) {

        if (demande.nom() == null || demande.nom().isBlank()) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Le nom de la recherche est obligatoire."
            );
        }

        if (demande.nom().trim().length() > 100) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Le nom ne doit pas dépasser 100 caractères."
            );
        }

        if (demande.motCle() != null && demande.motCle().length() > 150) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Le mot-clé ne doit pas dépasser 150 caractères."
            );
        }

        if (demande.competence() != null
                && demande.competence().length() > 150) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "La compétence ne doit pas dépasser 150 caractères."
            );
        }

        Developpeur developpeur = developpeurRepository.findByEmail(email)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "Développeur introuvable."
                ));

        RechercheSauvegardee recherche = new RechercheSauvegardee();

        recherche.setNom(demande.nom().trim());
        recherche.setMotCle(normaliser(demande.motCle()));
        recherche.setCompetence(normaliser(demande.competence()));
        recherche.setDeveloppeur(developpeur);

        return convertir(repository.save(recherche));
    }

    // Afficher les recherches du développeur connecté
    @Transactional(readOnly = true)
    public List<RechercheSauvegardeeResponse> lister(String email) {

        Developpeur developpeur = developpeurRepository.findByEmail(email)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "Développeur introuvable."
                ));

        return repository
                .findByDeveloppeur_IdOrderByDateCreationDesc(
                        developpeur.getId()
                )
                .stream()
                .map(this::convertir)
                .toList();
    }

    // Relancer une recherche sauvegardée
    @Transactional(readOnly = true)
    public PageOffresResponse relancer(
            Long id,
            String email,
            int page,
            int size) {

        RechercheSauvegardee recherche = trouverPourUtilisateur(id, email);

        return offreEmploiService.rechercher(
                recherche.getMotCle(),
                recherche.getCompetence(),
                page,
                size
        );
    }

    // Supprimer une recherche sauvegardée
    @Transactional
    public void supprimer(Long id, String email) {

        RechercheSauvegardee recherche = trouverPourUtilisateur(id, email);

        repository.delete(recherche);
    }

    private RechercheSauvegardee trouverPourUtilisateur(
            Long id,
            String email) {

        return repository.findByIdAndDeveloppeur_Email(id, email)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "Recherche sauvegardée introuvable."
                ));
    }

    private RechercheSauvegardeeResponse convertir(
            RechercheSauvegardee recherche) {

        return new RechercheSauvegardeeResponse(
                recherche.getId(),
                recherche.getNom(),
                recherche.getMotCle(),
                recherche.getCompetence(),
                recherche.getDateCreation()
        );
    }

    private String normaliser(String valeur) {
        return valeur == null || valeur.isBlank()
                ? null
                : valeur.trim();
    }
}
