
package com.devondeck.config;

import com.devondeck.security.JwtAuthenticationFilter;
import com.devondeck.repository.UtilisateurRepository;
import com.devondeck.service.JwtService;
import com.devondeck.service.TokenBlacklistService;

import java.util.List;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;

import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.boot.web.servlet.FilterRegistrationBean;

@Configuration
@EnableWebSecurity
public class SecurityConfig {

    @Bean
    public JwtAuthenticationFilter jwtAuthenticationFilter(
            JwtService jwtService,
            UtilisateurRepository utilisateurRepository,
            TokenBlacklistService tokenBlacklistService,
            @org.springframework.beans.factory.annotation.Value("${app.require-https:false}") boolean requireHttps) {

        return new JwtAuthenticationFilter(
                jwtService,
                utilisateurRepository,
                tokenBlacklistService, requireHttps
        );
    }
    @Bean
public FilterRegistrationBean<JwtAuthenticationFilter> jwtFilterRegistration(
        JwtAuthenticationFilter jwtAuthenticationFilter) {

    FilterRegistrationBean<JwtAuthenticationFilter> registration =
            new FilterRegistrationBean<>(jwtAuthenticationFilter);

    registration.setEnabled(false);

    return registration;
}

    // Configuration CORS pour le frontend React
    @Bean
    public CorsConfigurationSource corsConfigurationSource() {

        CorsConfiguration configuration = new CorsConfiguration();

        configuration.setAllowedOrigins(List.of(
                "http://localhost:3000",
                "http://localhost:3001",
                "http://localhost:3002"
        ));

        configuration.setAllowedMethods(List.of(
                "GET",
                "POST",
                "PUT",
                "PATCH",
                "DELETE",
                "OPTIONS"
        ));

        configuration.setAllowedHeaders(List.of("*"));
        configuration.setAllowCredentials(false);

        UrlBasedCorsConfigurationSource source =
                new UrlBasedCorsConfigurationSource();

        source.registerCorsConfiguration("/**", configuration);

        return source;
    }

    @Bean
    public SecurityFilterChain securityFilterChain(
            HttpSecurity http,
            JwtAuthenticationFilter jwtAuthenticationFilter,
            CorsConfigurationSource corsConfigurationSource) throws Exception {

        http
            .csrf(csrf -> csrf.disable())

            .cors(cors ->
                cors.configurationSource(corsConfigurationSource)
            )

            .sessionManagement(session -> session
                .sessionCreationPolicy(SessionCreationPolicy.STATELESS)
            )

            .formLogin(form -> form.disable())
            .httpBasic(basic -> basic.disable())

            .authorizeHttpRequests(auth -> auth
                .requestMatchers(HttpMethod.POST, "/api/auth/login", "/inscription/developpeur",
                        "/inscription/organisation").permitAll()
                .requestMatchers(HttpMethod.GET, "/api/job-offers/mes-offres",
                        "/api/job-offers/*/candidatures").hasRole("ORGANISATION")
                .requestMatchers(HttpMethod.GET, "/api/job-offers", "/api/job-offers/*").permitAll()
                .requestMatchers("/api/job-offers/**", "/api/job-offers").hasRole("ORGANISATION")
                .requestMatchers(HttpMethod.PATCH, "/api/candidatures/**").hasRole("ORGANISATION")
                .requestMatchers("/api/candidatures", "/api/candidatures/**", "/profil", "/profil/**")
                        .hasRole("DEVELOPPEUR")
                .requestMatchers("/api/developpeurs", "/api/developpeurs/**").hasRole("ORGANISATION")
                .requestMatchers(HttpMethod.POST, "/api/notifications").hasRole("ORGANISATION")
                .requestMatchers("/api/notifications", "/api/notifications/**",
                        "/api/messages", "/api/messages/**")
                        .hasAnyRole("ORGANISATION", "DEVELOPPEUR")
                .requestMatchers("/api/admin/**", "/api/administrateur/**").hasRole("ADMINISTRATEUR")
                .requestMatchers("/api/auth/me", "/api/auth/logout", "/api/auth/renouveler",
                        "/api/appareils/**").authenticated()
                .anyRequest().denyAll()
            )
            .exceptionHandling(exception -> exception
                .authenticationEntryPoint((request, response, ex) -> {
                    response.setStatus(401);
                    response.setContentType("application/json;charset=UTF-8");
                    response.getWriter().write("{\"message\":\"Connexion requise ou session expirée.\"}");
                })
                .accessDeniedHandler((request, response, ex) -> {
                    response.setStatus(403);
                    response.setContentType("application/json;charset=UTF-8");
                    response.getWriter().write("{\"message\":\"Accès refusé.\"}");
                })
            )

            .addFilterBefore(
                jwtAuthenticationFilter,
                UsernamePasswordAuthenticationFilter.class
            );

        return http.build();
    }

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }
}
