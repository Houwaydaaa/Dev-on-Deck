
package com.devondeck.service;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import org.springframework.web.multipart.MultipartFile;

import com.devondeck.dto.ExperienceRequest;
import com.devondeck.dto.ExperienceResponse;
import com.devondeck.dto.ProfilRequest;
import com.devondeck.dto.ProfilResponse;
import com.devondeck.entity.ExperienceProfessionnelle;
import com.devondeck.entity.ProfilDeveloppeur;
import com.devondeck.entity.Role;
import com.devondeck.entity.Utilisateur;
import com.devondeck.exception.AccesRefuseException;
import com.devondeck.exception.ConflitException;
import com.devondeck.exception.RessourceIntrouvableException;
import com.devondeck.repository.ProfilDeveloppeurRepository;

/**
 * Profil développeur (US-08).
 *
 * Gère les informations personnelles et professionnelles,
 * les compétences, les expériences et la photo de profil.
 */
@Service
public class ProfilService {

    private static final Set<String> LANGAGES_AUTORISES = Set.of(
            "JavaScript", "TypeScript", "Python", "Java", "C", "C++", "C#",
            "PHP", "Go", "Rust", "Kotlin", "Swift", "Dart", "Ruby", "SQL",
            "HTML/CSS"
    );

    private final ProfilDeveloppeurRepository profilRepo;
    private final AuthService authService;
    private final ProfilePhotoStorageService photoStorageService;

    public ProfilService(
            ProfilDeveloppeurRepository profilRepo,
            AuthService authService,
            ProfilePhotoStorageService photoStorageService) {

        this.profilRepo = profilRepo;
        this.authService = authService;
        this.photoStorageService = photoStorageService;
    }

    /**
     * Vérifie que le compte connecté appartient à un développeur.
     */
    private Utilisateur developpeur(String email) {

        Utilisateur u = authService.parEmail(email);

        if (u.getRole() != Role.DEVELOPPEUR) {
            throw new AccesRefuseException(
                    "Seul un développeur peut gérer ce profil."
            );
        }

        return u;
    }

    /**
     * Récupère le profil du développeur connecté.
     */
    @Transactional(readOnly = true)
    public ProfilResponse lire(String email) {

        Utilisateur u = developpeur(email);

        return profilRepo.findByUtilisateurId(u.getId())
                .map(ProfilService::versReponse)
                .orElseThrow(() -> new RessourceIntrouvableException(
                        "Aucun profil pour ce compte."
                ));
    }

    /**
     * Crée un profil pour le développeur connecté.
     */
    @Transactional
    public ProfilResponse creer(String email, ProfilRequest req) {

        Utilisateur u = developpeur(email);

        if (profilRepo.existsByUtilisateurId(u.getId())) {
            throw new ConflitException("Ce profil existe déjà.");
        }

        ProfilDeveloppeur profil = new ProfilDeveloppeur();
        profil.setUtilisateur(u);

        appliquer(profil, req);

        return versReponse(profilRepo.save(profil));
    }

    /**
     * Modifie les informations du profil existant.
     * La photo est gérée séparément.
     */
    @Transactional
    public ProfilResponse modifier(String email, ProfilRequest req) {

        Utilisateur u = developpeur(email);

        ProfilDeveloppeur profil = profilRepo.findByUtilisateurId(u.getId())
                .orElseThrow(() -> new RessourceIntrouvableException(
                        "Aucun profil pour ce compte."
                ));

        appliquer(profil, req);

        return versReponse(profilRepo.save(profil));
    }

    /**
     * Ajoute ou remplace la photo du développeur connecté.
     *
     * L'ancienne photo est supprimée uniquement après validation
     * de la transaction en base de données.
     */
    @Transactional
    public ProfilResponse modifierPhoto(String email, MultipartFile photo) {

        Utilisateur u = developpeur(email);

        ProfilDeveloppeur profil = profilRepo.findByUtilisateurId(u.getId())
                .orElseThrow(() -> new RessourceIntrouvableException(
                        "Aucun profil pour ce compte."
                ));

        // Enregistrement de la nouvelle image sur le serveur.
        String nouvellePhotoUrl = photoStorageService.enregistrer(photo);

        // Conservation temporaire de l'ancienne URL.
        String anciennePhotoUrl = profil.getPhotoUrl();

        try {
            profil.setPhotoUrl(nouvellePhotoUrl);

            ProfilDeveloppeur profilEnregistre = profilRepo.save(profil);

            // Suppression de l'ancien fichier seulement après validation
            // de la transaction, pour éviter une référence vers un fichier absent.
            supprimerApresValidation(
                    anciennePhotoUrl,
                    nouvellePhotoUrl
            );

            return versReponse(profilEnregistre);

        } catch (RuntimeException e) {

            // Si une erreur survient avant l'enregistrement, la nouvelle
            // image ne doit pas rester inutilement sur le serveur.
            photoStorageService.supprimer(nouvellePhotoUrl);

            throw e;
        }
    }

    /**
     * Supprime la photo du développeur connecté.
     *
     * L'URL est d'abord supprimée de la base de données.
     * Le fichier physique est supprimé après validation de la transaction.
     */
    @Transactional
    public ProfilResponse supprimerPhoto(String email) {

        Utilisateur u = developpeur(email);

        ProfilDeveloppeur profil = profilRepo.findByUtilisateurId(u.getId())
                .orElseThrow(() -> new RessourceIntrouvableException(
                        "Aucun profil pour ce compte."
                ));

        String anciennePhotoUrl = profil.getPhotoUrl();

        profil.setPhotoUrl(null);

        ProfilDeveloppeur profilEnregistre = profilRepo.save(profil);

        // La suppression physique est effectuée après le commit.
        supprimerApresValidation(anciennePhotoUrl, null);

        return versReponse(profilEnregistre);
    }

    /**
     * Enregistre une action à effectuer à la fin de la transaction.
     *
     * Si le commit réussit :
     * - anciennePhotoUrl est supprimée.
     *
     * Si le commit échoue :
     * - nouvellePhotoUrl est supprimée pour éviter un fichier orphelin.
     */
    private void supprimerApresValidation(
            String anciennePhotoUrl,
            String nouvellePhotoUrl) {

        if (!TransactionSynchronizationManager.isSynchronizationActive()) {
            throw new IllegalStateException(
                    "Aucune transaction active pour gérer la photo."
            );
        }

        TransactionSynchronizationManager.registerSynchronization(
                new TransactionSynchronization() {

                    @Override
                    public void afterCompletion(int status) {

                        if (status == STATUS_COMMITTED) {

                            if (anciennePhotoUrl != null
                                    && !anciennePhotoUrl.equals(nouvellePhotoUrl)) {

                                photoStorageService.supprimer(anciennePhotoUrl);
                            }

                        } else if (nouvellePhotoUrl != null) {

                            // La transaction a échoué : la nouvelle photo
                            // ne doit pas rester sans profil associé.
                            photoStorageService.supprimer(nouvellePhotoUrl);
                        }
                    }
                }
        );
    }

    /**
     * Applique les informations reçues depuis le frontend.
     */
    private static void appliquer(
            ProfilDeveloppeur profil,
            ProfilRequest req) {

        validerCompetencesPrincipales(req.competencesPrincipales());

        profil.setPrenom(req.prenom().trim());
        profil.setNom(req.nom().trim());
        profil.setTitreProfessionnel(req.titreProfessionnel().trim());
        profil.setVille(req.ville().trim());

        profil.setPortfolioUrl(vide(req.portfolioUrl()));
        profil.setBio(vide(req.bio()));
        profil.setDescription(vide(req.description()));

        profil.setCompetencesPrincipales(
                joindre(req.competencesPrincipales())
        );

        profil.setCompetencesSupplementaires(
                joindre(req.competencesSupplementaires())
        );

        // Si le frontend envoie les expériences, elles sont remplacées.
        // Sinon, les expériences déjà enregistrées sont conservées.
        if (req.experiencesProfessionnelles() != null) {
            remplacerExperiences(
                    profil,
                    req.experiencesProfessionnelles()
            );
        }
    }

    /**
     * Remplace les expériences professionnelles du profil.
     */
    private static void remplacerExperiences(
            ProfilDeveloppeur profil,
            List<ExperienceRequest> demandes) {

        if (demandes.size() > 20) {
            throw new IllegalArgumentException(
                    "20 expériences professionnelles maximum."
            );
        }

        profil.getExperiencesProfessionnelles().clear();

        for (ExperienceRequest demande : demandes) {

            if (demande.dateDebut() == null) {
                throw new IllegalArgumentException(
                        "La date de début est obligatoire."
                );
            }

            if (demande.dateFin() != null
                    && demande.dateFin().isBefore(demande.dateDebut())) {

                throw new IllegalArgumentException(
                        "La date de fin doit être après la date de début."
                );
            }

            if (demande.poste() == null || demande.poste().isBlank()) {
                throw new IllegalArgumentException(
                        "Le poste est obligatoire."
                );
            }

            if (demande.entreprise() == null
                    || demande.entreprise().isBlank()) {

                throw new IllegalArgumentException(
                        "L'entreprise est obligatoire."
                );
            }

            ExperienceProfessionnelle experience =
                    new ExperienceProfessionnelle();

            experience.setPoste(demande.poste().trim());
            experience.setEntreprise(demande.entreprise().trim());
            experience.setTypeContrat(vide(demande.typeContrat()));
            experience.setDateDebut(demande.dateDebut());

            LocalDate dateFin = demande.posteActuel()
                    ? null
                    : demande.dateFin();

            experience.setDateFin(dateFin);
            experience.setPosteActuel(demande.posteActuel());
            experience.setDescription(vide(demande.description()));

            experience.setProfilDeveloppeur(profil);

            profil.getExperiencesProfessionnelles().add(experience);
        }
    }

    /**
     * Vérifie les compétences principales.
     * Maximum 5 langages autorisés, sans doublons.
     */
    private static void validerCompetencesPrincipales(
            List<String> competences) {

        if (competences == null) {
            return;
        }

        if (competences.size() > 5) {
            throw new IllegalArgumentException(
                    "5 langages principaux maximum."
            );
        }

        Set<String> selection = new HashSet<>();

        for (String competence : competences) {

            if (competence == null
                    || !LANGAGES_AUTORISES.contains(competence.trim())) {

                throw new IllegalArgumentException(
                        "Une compétence principale n'est pas dans la liste autorisée."
                );
            }

            if (!selection.add(
                    competence.trim().toLowerCase(Locale.ROOT))) {

                throw new IllegalArgumentException(
                        "Une compétence principale ne peut pas être sélectionnée deux fois."
                );
            }
        }
    }

    /**
     * Transforme une chaîne vide en null.
     */
    private static String vide(String valeur) {

        return valeur == null || valeur.isBlank()
                ? null
                : valeur.trim();
    }

    /**
     * Transforme une liste de compétences en texte séparé par des lignes.
     */
    private static String joindre(List<String> valeurs) {

        if (valeurs == null) {
            return null;
        }

        List<String> propres = new ArrayList<>();
        Set<String> dejaAjoutees = new HashSet<>();

        for (String v : valeurs) {

            if (v != null && !v.isBlank()) {

                String propre = v.trim();

                if (dejaAjoutees.add(
                        propre.toLowerCase(Locale.ROOT))) {

                    propres.add(propre);
                }
            }
        }

        return propres.isEmpty()
                ? null
                : String.join("\n", propres);
    }

    /**
     * Transforme le texte enregistré en liste de compétences.
     */
    private static List<String> separer(String texte) {

        List<String> liste = new ArrayList<>();

        if (texte == null || texte.isBlank()) {
            return liste;
        }

        for (String ligne : texte.split("\n")) {

            if (!ligne.isBlank()) {
                liste.add(ligne.trim());
            }
        }

        return liste;
    }

    /**
     * Transforme l'entité ProfilDeveloppeur en ProfilResponse.
     */
    public static ProfilResponse versReponse(ProfilDeveloppeur p) {

        List<ExperienceResponse> experiences =
                p.getExperiencesProfessionnelles()
                        .stream()
                        .map(e -> new ExperienceResponse(
                                e.getId(),
                                e.getPoste(),
                                e.getEntreprise(),
                                e.getTypeContrat(),
                                e.getDateDebut(),
                                e.getDateFin(),
                                e.isPosteActuel(),
                                e.getDescription()
                        ))
                        .toList();

        return new ProfilResponse(
                p.getId(),
                p.getUtilisateur().getId(),
                p.getPrenom(),
                p.getNom(),
                p.getTitreProfessionnel(),
                p.getVille(),
                p.getPortfolioUrl(),
                p.getPhotoUrl(),
                p.getBio(),
                p.getDescription(),
                separer(p.getCompetencesPrincipales()),
                separer(p.getCompetencesSupplementaires()),
                experiences
        );
    }
}
