package com.devondeck.service;

import java.util.Locale;
import com.devondeck.entity.StatutCompte;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import com.devondeck.dto.AuthResponse;
import com.devondeck.entity.Developpeur;
import com.devondeck.entity.Organisation;
import com.devondeck.entity.Role;
import com.devondeck.entity.Utilisateur;
import com.devondeck.exception.IdentifiantsInvalidesException;
import com.devondeck.exception.RessourceIntrouvableException;
import com.devondeck.repository.UtilisateurRepository;

/** Connexion et conversion d'un compte en réponse JSON destinée aux clients. */
@Service
public class AuthService {

    private final UtilisateurRepository utilisateurRepository;
    private final PasswordEncoder passwordEncoder;

    public AuthService(UtilisateurRepository utilisateurRepository, PasswordEncoder passwordEncoder) {
        this.utilisateurRepository = utilisateurRepository;
        this.passwordEncoder = passwordEncoder;
    }

    /** Normalise l'email : sans espaces et en minuscules (Locale.ROOT : indépendant de la langue du système). */
    public static String normaliserEmail(String email) {
        return email.trim().toLowerCase(Locale.ROOT);
    }

    /** Vérifie email + mot de passe ; même erreur dans les deux cas d'échec. */
    public Utilisateur login(String email, String motDePasse) {
        Utilisateur utilisateur = utilisateurRepository.findByEmail(normaliserEmail(email))
                .orElseThrow(IdentifiantsInvalidesException::new);

// Refuser la connexion si le mot de passe est incorrect
// OU si le compte est suspendu.
if (!passwordEncoder.matches(motDePasse, utilisateur.getMotDePasseHache())
        || utilisateur.getStatut() != StatutCompte.ACTIF) {

    throw new IdentifiantsInvalidesException();
}

return utilisateur;
    }

    public Utilisateur parEmail(String email) {
        return utilisateurRepository.findByEmail(normaliserEmail(email))
                .orElseThrow(() -> new RessourceIntrouvableException("Compte introuvable."));
    }

    /** Données renvoyées au web et au mobile (jamais le mot de passe). */
    public AuthResponse versReponse(Utilisateur u) {
        if (u instanceof Developpeur d) {
            return new AuthResponse(d.getId(), d.getPrenom() + " " + d.getNom(), d.getPrenom(),
                    d.getEmail(), Role.DEVELOPPEUR, d.getPrenom(), d.getNom(), d.getVille());
        }
        if (u instanceof Organisation o) {
            return new AuthResponse(o.getId(), o.getNomOrganisation(), o.getNomOrganisation(),
                    o.getEmail(), Role.ORGANISATION, o.getPrenomContact(), o.getNomContact(), o.getVille());
        }
        return new AuthResponse(u.getId(), "Administrateur", "Administrateur",
                u.getEmail(), u.getRole(), "", "", "");
    }
}
