package com.devondeck.config;

import java.util.List;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import com.devondeck.entity.Gouvernorat;
import com.devondeck.entity.Role;
import com.devondeck.entity.Utilisateur;
import com.devondeck.repository.GouvernoratRepository;
import com.devondeck.repository.UtilisateurRepository;
import com.devondeck.service.AuthService;

/**
 * Au démarrage : remplit la table des gouvernorats (listes déroulantes des inscriptions)
 * et crée un compte administrateur si ADMIN_EMAIL et ADMIN_PASSWORD sont définis.
 */
@Component
public class DataInitializer implements CommandLineRunner {

    private static final List<String> GOUVERNORATS = List.of(
            "Ariana", "Béja", "Ben Arous", "Bizerte", "Gabès", "Gafsa",
            "Jendouba", "Kairouan", "Kasserine", "Kébili", "Le Kef", "Mahdia",
            "La Manouba", "Médenine", "Monastir", "Nabeul", "Sfax", "Sidi Bouzid",
            "Siliana", "Sousse", "Tataouine", "Tozeur", "Tunis", "Zaghouan");

    private final GouvernoratRepository gouvernoratRepository;
    private final UtilisateurRepository utilisateurRepository;
    private final PasswordEncoder passwordEncoder;
    private final String adminEmail;
    private final String adminPassword;

    public DataInitializer(GouvernoratRepository gouvernoratRepository,
                           UtilisateurRepository utilisateurRepository,
                           PasswordEncoder passwordEncoder,
                           @Value("${app.admin.email:}") String adminEmail,
                           @Value("${app.admin.password:}") String adminPassword) {
        this.gouvernoratRepository = gouvernoratRepository;
        this.utilisateurRepository = utilisateurRepository;
        this.passwordEncoder = passwordEncoder;
        this.adminEmail = adminEmail;
        this.adminPassword = adminPassword;
    }

    @Override
    public void run(String... args) {
        for (String nom : GOUVERNORATS) {
            if (gouvernoratRepository.findByNom(nom).isEmpty()) {
                Gouvernorat g = new Gouvernorat();
                g.setNom(nom);
                gouvernoratRepository.save(g);
            }
        }

        if (!adminEmail.isBlank() && !adminPassword.isBlank()) {
            String email = AuthService.normaliserEmail(adminEmail);
            if (!utilisateurRepository.existsByEmail(email)) {
                Utilisateur admin = new Utilisateur();
                admin.setEmail(email);
                admin.setRole(Role.ADMINISTRATEUR);
                admin.setMotDePasseHache(passwordEncoder.encode(adminPassword));
                utilisateurRepository.save(admin);
            }
        }
    }
}
