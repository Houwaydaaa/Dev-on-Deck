package com.devondeck.service;

import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.devondeck.dto.CompteAdministrateurResponse;
import com.devondeck.entity.Developpeur;
import com.devondeck.entity.Organisation;
import com.devondeck.entity.Role;
import com.devondeck.entity.StatutCompte;
import com.devondeck.entity.Utilisateur;
import com.devondeck.exception.RessourceIntrouvableException;
import com.devondeck.repository.UtilisateurRepository;

/**
 * Gestion des comptes depuis l'espace administrateur.
 */
@Service
public class AdministrationService {

    private final UtilisateurRepository utilisateurRepository;

    public AdministrationService(UtilisateurRepository utilisateurRepository) {
        this.utilisateurRepository = utilisateurRepository;
    }

    /**
     * Récupère les comptes développeurs et organisations.
     * Les administrateurs ne sont pas affichés dans cette liste.
     */
    @Transactional(readOnly = true)
    public List<CompteAdministrateurResponse> listerComptes() {

        return utilisateurRepository.findAll()
                .stream()
                .filter(u -> u.getRole() == Role.DEVELOPPEUR
                          || u.getRole() == Role.ORGANISATION)
                .map(this::convertirEnResponse)
                .toList();
    }

    /**
     * Modifie le statut d'un compte.
     *
     * L'administrateur connecté ne peut pas modifier son propre compte
     * ni modifier un autre compte administrateur par cette API.
     */
    @Transactional
    public CompteAdministrateurResponse modifierStatut(
            Long id,
            String nouveauStatut,
            String emailAdministrateur) {

        Utilisateur utilisateur = utilisateurRepository.findById(id)
                .orElseThrow(() ->
                        new RessourceIntrouvableException("Compte introuvable."));

        // Protection supplémentaire : seuls les comptes professionnels
        // sont gérables depuis cette page.
        if (utilisateur.getRole() == Role.ADMINISTRATEUR) {
            throw new IllegalArgumentException(
                    "La modification d'un compte administrateur est interdite.");
        }

        // Empêcher l'administrateur de suspendre son propre compte.
        if (utilisateur.getEmail().equalsIgnoreCase(emailAdministrateur)) {
            throw new IllegalArgumentException(
                    "Vous ne pouvez pas modifier votre propre compte.");
        }

        final StatutCompte statut;

        try {
            statut = StatutCompte.valueOf(nouveauStatut.trim().toUpperCase());
        } catch (Exception e) {
            throw new IllegalArgumentException(
                    "Statut invalide. Utilisez ACTIF ou SUSPENDU.");
        }

        utilisateur.setStatut(statut);

        // La modification est enregistrée dans PostgreSQL.
        Utilisateur utilisateurEnregistre =
                utilisateurRepository.save(utilisateur);

        return convertirEnResponse(utilisateurEnregistre);
    }

    /**
     * Transforme l'entité en données adaptées au frontend.
     */
    private CompteAdministrateurResponse convertirEnResponse(Utilisateur utilisateur) {

        String nom;
        String ville = "";

        if (utilisateur instanceof Developpeur developpeur) {

            nom = developpeur.getPrenom() + " " + developpeur.getNom();
            ville = developpeur.getVille();

        } else if (utilisateur instanceof Organisation organisation) {

            nom = organisation.getNomOrganisation();
            ville = organisation.getVille();

        } else {

            nom = "Compte utilisateur";
        }

        return new CompteAdministrateurResponse(
                utilisateur.getId(),
                nom,
                utilisateur.getEmail(),
                utilisateur.getRole().name(),
                utilisateur.getStatut().name(),
                utilisateur.getDateCreation(),
                ville
        );
    }
}