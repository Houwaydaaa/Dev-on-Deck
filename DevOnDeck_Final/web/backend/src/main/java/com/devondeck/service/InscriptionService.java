package com.devondeck.service;

import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.devondeck.dto.InscriptionDeveloppeurRequest;
import com.devondeck.dto.InscriptionOrganisationRequest;
import com.devondeck.entity.Developpeur;
import com.devondeck.entity.Gouvernorat;
import com.devondeck.entity.Organisation;
import com.devondeck.entity.Role;
import com.devondeck.exception.EmailDejaUtiliseException;
import com.devondeck.repository.DeveloppeurRepository;
import com.devondeck.repository.GouvernoratRepository;
import com.devondeck.repository.OrganisationRepository;
import com.devondeck.repository.UtilisateurRepository;

/** Création des comptes développeur et organisation (US-03 / US-04). */
@Service
public class InscriptionService {

    private final UtilisateurRepository utilisateurRepo;
    private final DeveloppeurRepository developpeurRepo;
    private final OrganisationRepository organisationRepo;
    private final GouvernoratRepository gouvernoratRepo;
    private final PasswordEncoder passwordEncoder;

    public InscriptionService(UtilisateurRepository utilisateurRepo,
                              DeveloppeurRepository developpeurRepo,
                              OrganisationRepository organisationRepo,
                              GouvernoratRepository gouvernoratRepo,
                              PasswordEncoder passwordEncoder) {
        this.utilisateurRepo = utilisateurRepo;
        this.developpeurRepo = developpeurRepo;
        this.organisationRepo = organisationRepo;
        this.gouvernoratRepo = gouvernoratRepo;
        this.passwordEncoder = passwordEncoder;
    }

    private Gouvernorat gouvernorat(String nom) {
        return gouvernoratRepo.findByNom(nom.trim())
                .orElseThrow(() -> new IllegalArgumentException("Gouvernorat introuvable : " + nom));
    }

    private String emailLibre(String email) {
        String normalise = AuthService.normaliserEmail(email);
        if (utilisateurRepo.existsByEmail(normalise)) {
            throw new EmailDejaUtiliseException();
        }
        return normalise;
    }

    @Transactional
    public void inscrireDeveloppeur(InscriptionDeveloppeurRequest req) {
        verifierTailleMotDePasse(req.getMotDePasse());
        String email = emailLibre(req.getEmail());
        Gouvernorat gouv = gouvernorat(req.getRegion());

        Developpeur dev = new Developpeur();
        dev.setRole(Role.DEVELOPPEUR);
        dev.setPrenom(req.getPrenom().trim());
        dev.setNom(req.getNom().trim());
        dev.setEmail(email);
        dev.setAdresse(req.getAdresse().trim());
        dev.setVille(req.getVille().trim());
        dev.setGouvernorat(gouv);
        dev.setMotDePasseHache(passwordEncoder.encode(req.getMotDePasse()));
        developpeurRepo.save(dev);
    }

    @Transactional
    public void inscrireOrganisation(InscriptionOrganisationRequest req) {
        verifierTailleMotDePasse(req.getMotDePasse());
        String email = emailLibre(req.getEmailContact());
        Gouvernorat gouv = gouvernorat(req.getRegion());

        Organisation org = new Organisation();
        org.setRole(Role.ORGANISATION);
        org.setNomOrganisation(req.getNomOrganisation().trim());
        org.setPrenomContact(req.getPrenomContact().trim());
        org.setNomContact(req.getNomContact().trim());
        org.setEmail(email);
        org.setAdresse(req.getAdresse().trim());
        org.setVille(req.getVille().trim());
        org.setGouvernorat(gouv);
        org.setMotDePasseHache(passwordEncoder.encode(req.getMotDePasse()));
        organisationRepo.save(org);
    }
    private void verifierTailleMotDePasse(String motDePasse) {
        if (motDePasse.getBytes(java.nio.charset.StandardCharsets.UTF_8).length > 72) {
            throw new IllegalArgumentException("Le mot de passe dépasse 72 octets.");
        }
    }
}
