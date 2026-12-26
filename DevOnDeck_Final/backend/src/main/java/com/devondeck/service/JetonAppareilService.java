
package com.devondeck.service;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.devondeck.dto.JetonAppareilRequest;
import com.devondeck.entity.JetonAppareil;
import com.devondeck.entity.Utilisateur;
import com.devondeck.exception.RessourceIntrouvableException;
import com.devondeck.repository.JetonAppareilRepository;
import com.devondeck.repository.UtilisateurRepository;

@Service
public class JetonAppareilService {

    private final JetonAppareilRepository jetonRepository;
    private final UtilisateurRepository utilisateurRepository;

    public JetonAppareilService(
            JetonAppareilRepository jetonRepository,
            UtilisateurRepository utilisateurRepository) {
        this.jetonRepository = jetonRepository;
        this.utilisateurRepository = utilisateurRepository;
    }

    @Transactional
    public void enregistrer(String email, JetonAppareilRequest request) {

        Utilisateur utilisateur = utilisateurRepository.findByEmail(email)
                .orElseThrow(() ->
                        new RessourceIntrouvableException(
                                "Utilisateur introuvable."));

        JetonAppareil jeton = jetonRepository
                .findByToken(request.token())
                .orElseGet(JetonAppareil::new);

        jeton.setToken(request.token());
        jeton.setPlateforme(request.plateforme());
        jeton.setUtilisateur(utilisateur);

        jetonRepository.save(jeton);
    }

    @Transactional
    public void supprimer(String email, String token) {

        jetonRepository.deleteByUtilisateur_EmailAndToken(email, token);
    }
}