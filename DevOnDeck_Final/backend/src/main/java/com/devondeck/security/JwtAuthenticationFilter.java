package com.devondeck.security;

import java.io.IOException;
import java.util.List;

import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.filter.OncePerRequestFilter;

import com.devondeck.entity.Utilisateur;
import com.devondeck.repository.UtilisateurRepository;
import com.devondeck.service.JwtService;
import com.devondeck.service.TokenBlacklistService;
import com.devondeck.entity.StatutCompte;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * Lit "Authorization: Bearer xxx", valide le token et authentifie l'utilisateur.
 * Il ne REFUSE jamais lui-même : c'est SecurityConfig qui renvoie 401 si la route l'exige.
 * Volontairement SANS @Component : il est créé dans SecurityConfig (sinon il s'exécuterait deux fois).
 */
public class JwtAuthenticationFilter extends OncePerRequestFilter {

    private final JwtService jwtService;
    private final UtilisateurRepository utilisateurRepository;
    private final TokenBlacklistService tokenBlacklistService;
    private final boolean requireHttps;

    public JwtAuthenticationFilter(JwtService jwtService,
                                   UtilisateurRepository utilisateurRepository,
                                   TokenBlacklistService tokenBlacklistService, boolean requireHttps) {
        this.jwtService = jwtService;
        this.utilisateurRepository = utilisateurRepository;
        this.tokenBlacklistService = tokenBlacklistService;
        this.requireHttps = requireHttps;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain filterChain) throws ServletException, IOException {

        if (requireHttps && !request.isSecure()) {
            response.setStatus(403);
            response.setContentType("application/json;charset=UTF-8");
            response.getWriter().write("{\"message\":\"Une connexion HTTPS est obligatoire.\"}");
            return;
        }
        String authorizationHeader = request.getHeader("Authorization");

        if (authorizationHeader != null && authorizationHeader.startsWith("Bearer ")) {
            String token = authorizationHeader.substring(7);

            try {
                // Lève une exception si le token est expiré ou falsifié.
                String email = jwtService.extractEmail(token);

                if (SecurityContextHolder.getContext().getAuthentication() == null) {
                    Utilisateur utilisateur = utilisateurRepository.findByEmail(email).orElse(null);

                if (utilisateur != null
                        && utilisateur.getStatut() == StatutCompte.ACTIF
                        && jwtService.isTokenValid(token, email)
                        && !tokenBlacklistService.isTokenRevoked(token)) {

                        // Le préfixe ROLE_ permet d'utiliser hasRole("DEVELOPPEUR").
                        var authorities = List.of(
                                new SimpleGrantedAuthority("ROLE_" + utilisateur.getRole().name()));

                        var authentication = new UsernamePasswordAuthenticationToken(email, null, authorities);
                        SecurityContextHolder.getContext().setAuthentication(authentication);
                    }
                }
            } catch (Exception e) {
                // Token invalide/expiré : on reste non authentifié.
                SecurityContextHolder.clearContext();
            }
        }

        filterChain.doFilter(request, response);
    }
}
