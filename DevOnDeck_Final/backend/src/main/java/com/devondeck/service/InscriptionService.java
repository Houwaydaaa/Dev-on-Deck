
package com.devondeck.service;

import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import com.devondeck.dto.InscriptionDeveloppeurRequest;
import com.devondeck.dto.InscriptionOrganisationRequest;
import com.devondeck.entity.Developpeur;
import com.devondeck.entity.Gouvernorat;
import com.devondeck.entity.Organisation;
import com.devondeck.entity.ProfilDeveloppeur;
import com.devondeck.entity.Role;
import com.devondeck.exception.EmailDejaUtiliseException;
import com.devondeck.repository.DeveloppeurRepository;
import com.devondeck.repository.GouvernoratRepository;
import com.devondeck.repository.OrganisationRepository;
import com.devondeck.repository.ProfilDeveloppeurRepository;
import com.devondeck.repository.UtilisateurRepository;

/**
 * Création des comptes développeur et organisation (US-03 / US-04).
 *
 * La photo du développeur est facultative.
 * Elle est stockée sur le disque du serveur.
 * Seule son URL est enregistrée dans la base de données.
 */
@Service
public class InscriptionService {

    private final UtilisateurRepository utilisateurRepo;
    private final DeveloppeurRepository developpeurRepo;
    private final OrganisationRepository organisationRepo;
    private final GouvernoratRepository gouvernoratRepo;
    private final ProfilDeveloppeurRepository profilRepo;
    private final PasswordEncoder passwordEncoder;
    private final ProfilePhotoStorageService photoStorageService;

    public InscriptionService(
            UtilisateurRepository utilisateurRepo,
            DeveloppeurRepository developpeurRepo,
            OrganisationRepository organisationRepo,
            GouvernoratRepository gouvernoratRepo,
            ProfilDeveloppeurRepository profilRepo,
            PasswordEncoder passwordEncoder,
            ProfilePhotoStorageService photoStorageService) {

        this.utilisateurRepo = utilisateurRepo;
        this.developpeurRepo = developpeurRepo;
        this.organisationRepo = organisationRepo;
        this.gouvernoratRepo = gouvernoratRepo;
        this.profilRepo = profilRepo;
        this.passwordEncoder = passwordEncoder;
        this.photoStorageService = photoStorageService;
    }

    /**
     * Recherche le gouvernorat correspondant au nom fourni.
     */
    private Gouvernorat gouvernorat(String nom) {
        return gouvernoratRepo.findByNom(nom.trim())
                .orElseThrow(() ->
                        new IllegalArgumentException(
                                "Gouvernorat introuvable : " + nom
                        )
                );
    }

    /**
     * Vérifie que l'adresse e-mail n'est pas déjà utilisée.
     */
    private String emailLibre(String email) {
        String normalise = AuthService.normaliserEmail(email);

        if (utilisateurRepo.existsByEmail(normalise)) {
            throw new EmailDejaUtiliseException();
        }

        return normalise;
    }

    /**
     * Inscription classique d'un développeur sans photo.
     *
     * Cette méthode conserve la compatibilité avec l'ancien formulaire.
     */
    @Transactional
    public void inscrireDeveloppeur(InscriptionDeveloppeurRequest req) {
        creerCompteDeveloppeur(req, null);
    }

    /**
     * Inscription d'un développeur avec une photo facultative.
     *
     * Si photo est null ou vide, le compte est créé sans photo.
     */
    @Transactional
    public void inscrireDeveloppeur(
            InscriptionDeveloppeurRequest req,
            MultipartFile photo) {

        creerCompteDeveloppeur(req, photo);
    }

    /**
     * Méthode commune de création du compte et du profil développeur.
     */
    private void creerCompteDeveloppeur(
            InscriptionDeveloppeurRequest req,
            MultipartFile photo) {

        verifierTailleMotDePasse(req.getMotDePasse());

        String email = emailLibre(req.getEmail());
        Gouvernorat gouv = gouvernorat(req.getRegion());

        // 1. Création du compte développeur.
        Developpeur dev = new Developpeur();

        dev.setRole(Role.DEVELOPPEUR);
        dev.setPrenom(req.getPrenom().trim());
        dev.setNom(req.getNom().trim());
        dev.setEmail(email);
        dev.setAdresse(req.getAdresse().trim());
        dev.setVille(req.getVille().trim());
        dev.setGouvernorat(gouv);
        dev.setMotDePasseHache(
                passwordEncoder.encode(req.getMotDePasse())
        );

        Developpeur developpeurEnregistre = developpeurRepo.save(dev);

        // 2. Création automatique du profil développeur.
        ProfilDeveloppeur profil = new ProfilDeveloppeur();

        profil.setUtilisateur(developpeurEnregistre);
        profil.setPrenom(req.getPrenom().trim());
        profil.setNom(req.getNom().trim());
        profil.setTitreProfessionnel("Développeur");
        profil.setVille(req.getVille().trim());

        // 3. Enregistrement facultatif de la photo.
        String photoUrl = null;

        if (photo != null && !photo.isEmpty()) {
            photoUrl = photoStorageService.enregistrer(photo);
            profil.setPhotoUrl(photoUrl);
        }

        try {
            // 4. Sauvegarde du profil avec son URL de photo éventuelle.
            profilRepo.save(profil);

        } catch (RuntimeException e) {

            // Si la sauvegarde du profil échoue, on évite de conserver
            // un fichier photo qui ne serait associé à aucun profil.
            if (photoUrl != null) {
                try {
                    photoStorageService.supprimer(photoUrl);
                } catch (RuntimeException suppressionErreur) {
                    e.addSuppressed(suppressionErreur);
                }
            }

            throw e;
        }
    }

    /**
     * Inscription d'une organisation.
     * Cette fonctionnalité reste inchangée.
     */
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
        org.setMotDePasseHache(
                passwordEncoder.encode(req.getMotDePasse())
        );

        organisationRepo.save(org);
    }

    /**
     * Vérifie la limite de 72 octets du mot de passe.
     */
    private void verifierTailleMotDePasse(String motDePasse) {
        if (motDePasse.getBytes(
                java.nio.charset.StandardCharsets.UTF_8
        ).length > 72) {

            throw new IllegalArgumentException(
                    "Le mot de passe dépasse 72 octets."
            );
        }
    }
}
