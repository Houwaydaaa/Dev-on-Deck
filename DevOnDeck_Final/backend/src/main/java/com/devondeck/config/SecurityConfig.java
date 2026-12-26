
package com.devondeck.config;

import com.devondeck.security.JwtAuthenticationFilter;
import com.devondeck.repository.UtilisateurRepository;
import com.devondeck.service.JwtService;
import com.devondeck.service.TokenBlacklistService;

import java.util.Arrays;
import java.util.List;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.web.servlet.FilterRegistrationBean;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;

import org.springframework.security.authorization.AuthorizationDecision;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

@Configuration
@EnableWebSecurity
public class SecurityConfig {

    /**
     * Création du filtre JWT.
     * Il vérifie le token et charge l'utilisateur authentifié.
     */
    @Bean
    public JwtAuthenticationFilter jwtAuthenticationFilter(
            JwtService jwtService,
            UtilisateurRepository utilisateurRepository,
            TokenBlacklistService tokenBlacklistService,
            @Value("${app.require-https:false}") boolean requireHttps) {

        return new JwtAuthenticationFilter(
                jwtService,
                utilisateurRepository,
                tokenBlacklistService,
                requireHttps
        );
    }

    /**
     * Empêche l'enregistrement automatique du filtre JWT
     * dans la chaîne des filtres Servlet.
     * Il sera ajouté manuellement dans Spring Security.
     */
    @Bean
    public FilterRegistrationBean<JwtAuthenticationFilter> jwtFilterRegistration(
            JwtAuthenticationFilter jwtAuthenticationFilter) {

        FilterRegistrationBean<JwtAuthenticationFilter> registration =
                new FilterRegistrationBean<>(jwtAuthenticationFilter);

        registration.setEnabled(false);

        return registration;
    }

    /**
     * Configuration CORS.
     * Les origines autorisées sont récupérées depuis application.properties.
     */
    @Bean
    public CorsConfigurationSource corsConfigurationSource(
            @Value("${app.cors.allowed-origin-patterns}") String allowedOriginPatterns) {

        CorsConfiguration configuration = new CorsConfiguration();

        // Lire les origines séparées par des virgules.
        List<String> origins = Arrays.stream(
                allowedOriginPatterns.split(",")
        )
                .map(String::trim)
                .filter(origin -> !origin.isEmpty())
                .toList();

        configuration.setAllowedOriginPatterns(origins);

        // Méthodes HTTP autorisées.
        configuration.setAllowedMethods(List.of(
                "GET",
                "POST",
                "PUT",
                "PATCH",
                "DELETE",
                "OPTIONS"
        ));

        // Autoriser les headers nécessaires, notamment Authorization.
        configuration.setAllowedHeaders(List.of("*"));

        // Pas de cookies d'authentification cross-origin.
        // L'authentification utilise les tokens JWT.
        configuration.setAllowCredentials(false);

        UrlBasedCorsConfigurationSource source =
                new UrlBasedCorsConfigurationSource();

        source.registerCorsConfiguration("/**", configuration);

        return source;
    }

    /**
     * Configuration principale de Spring Security.
     */
    @Bean
    public SecurityFilterChain securityFilterChain(
            HttpSecurity http,
            JwtAuthenticationFilter jwtAuthenticationFilter,
            CorsConfigurationSource corsConfigurationSource) throws Exception {

        http
                // Désactivation CSRF : API stateless avec JWT.
                .csrf(csrf -> csrf.disable())

                // Activation CORS.
                .cors(cors ->
                        cors.configurationSource(corsConfigurationSource)
                )

                // Aucune session HTTP côté serveur.
                .sessionManagement(session -> session
                        .sessionCreationPolicy(SessionCreationPolicy.STATELESS)
                )

                // Désactivation des authentifications par formulaire et HTTP Basic.
                .formLogin(form -> form.disable())
                .httpBasic(basic -> basic.disable())

                // Règles d'accès aux endpoints.
                .authorizeHttpRequests(auth -> auth

                        // Consultation publique des photos de profil.
                        // Les images peuvent être affichées sans connexion.
                        .requestMatchers(
                                HttpMethod.GET,
                                "/media/profile-photos/**"
                        ).permitAll()

                        // Connexion et inscription publiques.
                        .requestMatchers(
                                HttpMethod.POST,
                                "/api/auth/login",
                                "/inscription/developpeur",
                                "/inscription/organisation"
                        ).permitAll()

                        // Consultation des offres et candidatures :
                        // réservée aux organisations pour ces routes.
                        .requestMatchers(
                                HttpMethod.GET,
                                "/api/job-offers/mes-offres",
                                "/api/job-offers/*/candidatures"
                        ).hasRole("ORGANISATION")

                        // Consultation publique des offres.
                        .requestMatchers(
                                HttpMethod.GET,
                                "/api/job-offers",
                                "/api/job-offers/*"
                        ).permitAll()

                        // Gestion des offres par les organisations.
                        .requestMatchers(
                                "/api/job-offers/**",
                                "/api/job-offers"
                        ).hasRole("ORGANISATION")

                        // Gestion des candidatures par les organisations.
                        .requestMatchers(
                                HttpMethod.PATCH,
                                "/api/candidatures/**"
                        ).hasRole("ORGANISATION")

                        // Espace développeur.
                        .requestMatchers(
                                "/api/candidatures",
                                "/api/candidatures/**",
                                "/profil",
                                "/profil/**"
                        ).hasRole("DEVELOPPEUR")

                        // Liste et recherche des talents :
                        // visiteurs anonymes et organisations uniquement.
                        // Les développeurs connectés sont refusés.
                        .requestMatchers(
                                HttpMethod.GET,
                                "/api/developpeurs",
                                "/api/developpeurs/recherche"
                        ).access((authentication, context) -> {

                            var utilisateur = authentication.get();

                            boolean visiteur = utilisateur == null
                                    || utilisateur.getAuthorities().stream()
                                            .anyMatch(a ->
                                                    a.getAuthority().equals("ROLE_ANONYMOUS")
                                            );

                            boolean organisation = utilisateur != null
                                    && utilisateur.getAuthorities().stream()
                                            .anyMatch(a ->
                                                    a.getAuthority().equals("ROLE_ORGANISATION")
                                            );

                            return new AuthorizationDecision(
                                    visiteur || organisation
                            );
                        })

                        // Détail complet d'un développeur :
                        // organisations uniquement.
                        .requestMatchers(
                                HttpMethod.GET,
                                "/api/developpeurs/**"
                        ).hasRole("ORGANISATION")

                        // Autres opérations sur les développeurs :
                        // organisations uniquement.
                        .requestMatchers(
                                "/api/developpeurs",
                                "/api/developpeurs/**"
                        ).hasRole("ORGANISATION")

                        // Matching réservé aux organisations.
                        .requestMatchers(
                                "/api/matching",
                                "/api/matching/**"
                        ).hasRole("ORGANISATION")

                        // Création des notifications par les organisations.
                        .requestMatchers(
                                HttpMethod.POST,
                                "/api/notifications"
                        ).hasRole("ORGANISATION")

                        // Notifications et messagerie.
                        .requestMatchers(
                                "/api/notifications",
                                "/api/notifications/**",
                                "/api/messages",
                                "/api/messages/**"
                        ).hasAnyRole("ORGANISATION", "DEVELOPPEUR")

                        // Administration.
                        .requestMatchers(
                                "/api/admin/**",
                                "/api/administrateur/**"
                        ).hasRole("ADMINISTRATEUR")

                        // Endpoints nécessitant une authentification.
                        .requestMatchers(
                                "/api/auth/me",
                                "/api/auth/logout",
                                "/api/auth/renouveler",
                                "/api/appareils/**"
                        ).authenticated()

                        // US-32 : recherches sauvegardées.
                        .requestMatchers(
                                "/api/recherches-sauvegardees",
                                "/api/recherches-sauvegardees/**"
                        ).hasRole("DEVELOPPEUR")

                        // Tout endpoint non déclaré est interdit.
                        .anyRequest().denyAll()
                )

                // Réponses JSON personnalisées pour les erreurs de sécurité.
                .exceptionHandling(exception -> exception

                        // Utilisateur non authentifié.
                        .authenticationEntryPoint((request, response, ex) -> {
                            response.setStatus(401);
                            response.setContentType("application/json;charset=UTF-8");
                            response.getWriter().write(
                                    "{\"message\":\"Connexion requise ou session expirée.\"}"
                            );
                        })

                        // Utilisateur authentifié sans autorisation suffisante.
                        .accessDeniedHandler((request, response, ex) -> {
                            response.setStatus(403);
                            response.setContentType("application/json;charset=UTF-8");
                            response.getWriter().write(
                                    "{\"message\":\"Accès refusé.\"}"
                            );
                        })
                )

                // Insertion du filtre JWT avant le filtre d'authentification standard.
                .addFilterBefore(
                        jwtAuthenticationFilter,
                        UsernamePasswordAuthenticationFilter.class
                );

        return http.build();
    }

    /**
     * Encodeur BCrypt pour les mots de passe.
     */
    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }
}
