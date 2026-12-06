package com.devondeck.controller;

import java.util.Map;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.devondeck.dto.AuthResponse;
import com.devondeck.dto.LoginRequest;
import com.devondeck.entity.Utilisateur;
import com.devondeck.service.AuthService;
import com.devondeck.service.JwtService;
import com.devondeck.service.TokenBlacklistService;

import jakarta.validation.Valid;

/** Connexion : POST /api/auth/login, POST /api/auth/logout, GET /api/auth/me. */
@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final AuthService authService;
    private final JwtService jwtService;
    private final TokenBlacklistService tokenBlacklistService;

    public AuthController(AuthService authService,
                          JwtService jwtService,
                          TokenBlacklistService tokenBlacklistService) {
        this.authService = authService;
        this.jwtService = jwtService;
        this.tokenBlacklistService = tokenBlacklistService;
    }

    /** Renvoie le token JWT et les informations du compte, dont son rôle. */
    @PostMapping("/login")
    public ResponseEntity<Map<String, Object>> login(@Valid @RequestBody LoginRequest request) {
        Utilisateur utilisateur = authService.login(request.email(), request.password());
        String token = jwtService.generateToken(utilisateur.getEmail(), utilisateur.getRole().name());
        return ResponseEntity.ok(Map.<String, Object>of(
                "token", token,
                "user", authService.versReponse(utilisateur)));
    }

    /** Compte lié au token (sert aux clients à vérifier qu'une session est toujours valide). */
    @GetMapping("/me")
    public AuthResponse me(Authentication authentication) {
        return authService.versReponse(authService.parEmail(authentication.getName()));
    }

    /** Déconnexion : le token est mis en liste noire jusqu'à son expiration. */
    @PostMapping("/logout")
    public ResponseEntity<Map<String, String>> logout(
            @RequestHeader(value = "Authorization", required = false) String authorizationHeader) {

        if (authorizationHeader == null || !authorizationHeader.startsWith("Bearer ")) {
            return ResponseEntity.badRequest().body(Map.of("message", "Token manquant."));
        }
        String token = authorizationHeader.substring(7);
        try {
            tokenBlacklistService.revokeToken(token, jwtService.getExpirationTime(token));
            return ResponseEntity.ok(Map.of("message", "Déconnexion réussie."));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(Map.of("message", "Token invalide ou expiré."));
        }
    }
}
