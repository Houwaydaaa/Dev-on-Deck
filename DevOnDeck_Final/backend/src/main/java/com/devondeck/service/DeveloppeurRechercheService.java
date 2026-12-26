
package com.devondeck.service;

import java.util.ArrayList;
import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.devondeck.dto.DeveloppeurPublicResponse;
import com.devondeck.dto.ProfilResponse;
import com.devondeck.entity.ProfilDeveloppeur;
import com.devondeck.exception.RessourceIntrouvableException;
import com.devondeck.repository.ProfilDeveloppeurRepository;

@Service
public class DeveloppeurRechercheService {

    private final ProfilDeveloppeurRepository profilRepository;

    public DeveloppeurRechercheService(
            ProfilDeveloppeurRepository profilRepository) {
        this.profilRepository = profilRepository;
    }

    /**
     * Retourne la liste des développeurs avec uniquement
     * les informations autorisées pour l'affichage public.
     */
    @Transactional(readOnly = true)
    public List<DeveloppeurPublicResponse> lister() {
        return profilRepository.findAll()
                .stream()
                .map(this::versProfilPublic)
                .toList();
    }

    /**
     * Recherche des développeurs par compétences.
     * Les résultats restent limités aux informations publiques.
     */
    @Transactional(readOnly = true)
    public List<DeveloppeurPublicResponse> rechercher(
            String competences) {

        return profilRepository.rechercherParCompetences(competences)
                .stream()
                .map(this::versProfilPublic)
                .toList();
    }

    /**
     * Retourne le profil complet d'un développeur.
     * Cette méthode est réservée aux organisations côté sécurité.
     */
    @Transactional(readOnly = true)
    public ProfilResponse obtenir(Long id) {
        return profilRepository.findById(id)
                .map(ProfilService::versReponse)
                .orElseThrow(() -> new RessourceIntrouvableException(
                        "Profil developpeur introuvable."
                ));
    }

    /**
     * Convertit un profil complet en version publique abrégée.
     */
    private DeveloppeurPublicResponse versProfilPublic(
            ProfilDeveloppeur profil) {

        return new DeveloppeurPublicResponse(
                profil.getId(),
                profil.getPrenom(),
                profil.getNom(),
                profil.getTitreProfessionnel(),
                profil.getVille(),
                separerCompetences(profil.getCompetencesPrincipales())
        );
    }

    /**
     * Transforme les compétences principales stockées
     * sous forme de texte séparé par des retours à la ligne
     * en une liste de chaînes.
     */
    private List<String> separerCompetences(String texte) {

        List<String> resultat = new ArrayList<>();

        if (texte == null || texte.isBlank()) {
            return resultat;
        }

        for (String competence : texte.split("\\n")) {
            if (!competence.isBlank()) {
                resultat.add(competence.trim());
            }
        }

        return resultat;
    }
}
