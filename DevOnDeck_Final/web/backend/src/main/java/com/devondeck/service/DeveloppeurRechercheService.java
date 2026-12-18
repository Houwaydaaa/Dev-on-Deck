
package com.devondeck.service;

import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.devondeck.dto.ProfilResponse;
import com.devondeck.exception.RessourceIntrouvableException;
import com.devondeck.repository.ProfilDeveloppeurRepository;

@Service
public class DeveloppeurRechercheService {

    private final ProfilDeveloppeurRepository profilRepository;

    public DeveloppeurRechercheService(
            ProfilDeveloppeurRepository profilRepository) {
        this.profilRepository = profilRepository;
    }

    @Transactional(readOnly = true)
    public List<ProfilResponse> lister() {
        return profilRepository.findAll()
                .stream()
                .map(ProfilService::versReponse)
                .toList();
    }


    @Transactional(readOnly = true)
    public List<ProfilResponse> rechercher(String competences) {
        return profilRepository.rechercherParCompetences(competences)
                .stream()
                .map(ProfilService::versReponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public ProfilResponse obtenir(Long id) {
        return profilRepository.findById(id)
                .map(ProfilService::versReponse)
                .orElseThrow(() -> new RessourceIntrouvableException(
                        "Profil développeur introuvable."
                ));
    }
}

