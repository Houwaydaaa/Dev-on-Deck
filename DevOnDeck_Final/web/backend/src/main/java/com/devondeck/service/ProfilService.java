
package com.devondeck.service;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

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
 * Le compte est toujours identifié par le JWT.
 */
@Service
public class ProfilService {

    private static final Set<String> LANGAGES_AUTORISES = Set.of(
            "JavaScript", "TypeScript", "Python", "Java", "C", "C++", "C#",
            "PHP", "Go", "Rust", "Kotlin", "Swift", "Dart", "Ruby", "SQL", "HTML/CSS"
    );

    private final ProfilDeveloppeurRepository profilRepo;
    private final AuthService authService;

    public ProfilService(ProfilDeveloppeurRepository profilRepo, AuthService authService) {
        this.profilRepo = profilRepo;
        this.authService = authService;
    }

    private Utilisateur developpeur(String email) {
        Utilisateur u = authService.parEmail(email);

        if (u.getRole() != Role.DEVELOPPEUR) {
            throw new AccesRefuseException("Seul un développeur peut gérer ce profil.");
        }

        return u;
    }

    @Transactional(readOnly = true)
    public ProfilResponse lire(String email) {
        Utilisateur u = developpeur(email);

        return profilRepo.findByUtilisateurId(u.getId())
                .map(ProfilService::versReponse)
                .orElseThrow(() -> new RessourceIntrouvableException(
                        "Aucun profil pour ce compte."
                ));
    }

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

    private static void appliquer(ProfilDeveloppeur profil, ProfilRequest req) {

        validerCompetencesPrincipales(req.competencesPrincipales());

        profil.setPrenom(req.prenom().trim());
        profil.setNom(req.nom().trim());
        profil.setTitreProfessionnel(req.titreProfessionnel().trim());
        profil.setVille(req.ville().trim());

        profil.setPortfolioUrl(vide(req.portfolioUrl()));
        profil.setBio(vide(req.bio()));
        profil.setDescription(vide(req.description()));

        profil.setCompetencesPrincipales(joindre(req.competencesPrincipales()));
        profil.setCompetencesSupplementaires(joindre(req.competencesSupplementaires()));

        // Ken frontend b3ath liste expériences, nbadlouha
        // Ken ma b3athch champ, nkhaliw les expériences kif ma houma
        if (req.experiencesProfessionnelles() != null) {
            remplacerExperiences(profil, req.experiencesProfessionnelles());
        }
    }

    private static void remplacerExperiences(
            ProfilDeveloppeur profil,
            List<ExperienceRequest> demandes) {

        if (demandes.size() > 20) {
            throw new IllegalArgumentException(
                    "20 expériences professionnelles maximum."
            );
        }

        // Na7iw les anciennes expériences
        profil.getExperiencesProfessionnelles().clear();

        // Nzidou les nouvelles expériences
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
                throw new IllegalArgumentException("Le poste est obligatoire.");
            }

            if (demande.entreprise() == null || demande.entreprise().isBlank()) {
                throw new IllegalArgumentException("L'entreprise est obligatoire.");
            }

            ExperienceProfessionnelle experience = new ExperienceProfessionnelle();

            experience.setPoste(demande.poste().trim());
            experience.setEntreprise(demande.entreprise().trim());
            experience.setTypeContrat(vide(demande.typeContrat()));
            experience.setDateDebut(demande.dateDebut());

            // Ken poste actuel, date fin teb9a null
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

    private static void validerCompetencesPrincipales(List<String> competences) {

        if (competences == null) return;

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

            if (!selection.add(competence.trim().toLowerCase(Locale.ROOT))) {
                throw new IllegalArgumentException(
                        "Une compétence principale ne peut pas être sélectionnée deux fois."
                );
            }
        }
    }

    private static String vide(String valeur) {
        return valeur == null || valeur.isBlank() ? null : valeur.trim();
    }

    private static String joindre(List<String> valeurs) {

        if (valeurs == null) return null;

        List<String> propres = new ArrayList<>();
        Set<String> dejaAjoutees = new HashSet<>();

        for (String v : valeurs) {

            if (v != null && !v.isBlank()) {

                String propre = v.trim();

                if (dejaAjoutees.add(propre.toLowerCase(Locale.ROOT))) {
                    propres.add(propre);
                }
            }
        }

        return propres.isEmpty() ? null : String.join("\n", propres);
    }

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
                p.getBio(),
                p.getDescription(),
                separer(p.getCompetencesPrincipales()),
                separer(p.getCompetencesSupplementaires()),
                experiences
        );
    }
}
