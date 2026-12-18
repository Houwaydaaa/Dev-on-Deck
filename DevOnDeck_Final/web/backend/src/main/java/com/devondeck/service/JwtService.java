package com.devondeck.service;

import java.nio.charset.StandardCharsets;
import java.util.Date;

import javax.crypto.SecretKey;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;

/**
 * Génération et vérification des tokens JWT (signature HMAC-SHA).
 * La clé secrète vient de la variable d'environnement JWT_SECRET (32 caractères minimum).
 */
@Service
public class JwtService {

    /** Durée de vie d'un token : 1 heure (en millisecondes). */
    private static final long EXPIRATION_TIME = 1000L * 60 * 60;

    private final SecretKey signingKey;

    public JwtService(@Value("${jwt.secret}") String secret) {
        // En développement, une clé aléatoire évite de publier une clé partagée.
        byte[] cle = secret.getBytes(StandardCharsets.UTF_8);
        if (secret.isBlank()) {
            cle = new byte[32];
            new java.security.SecureRandom().nextBytes(cle);
        }
        this.signingKey = Keys.hmacShaKeyFor(cle);
    }

    /** Crée un token dont le "subject" est l'email ; le rôle est ajouté à titre informatif. */
    public String generateToken(String email, String role) {
        return Jwts.builder()
                .subject(email)
                .id(java.util.UUID.randomUUID().toString())
                .claim("role", role)
                .issuedAt(new Date())
                .expiration(new Date(System.currentTimeMillis() + EXPIRATION_TIME))
                .signWith(signingKey)
                .compact();
    }

    /** Lit l'email dans le token. Lève une exception si signature/date invalide. */
    public String extractEmail(String token) {
        return parseClaims(token).getSubject();
    }

    /** Vrai si le token est valide ET appartient bien à cet email. */
    public boolean isTokenValid(String token, String email) {
        try {
            return email.equals(extractEmail(token));
        } catch (Exception e) {
            return false;
        }
    }

    /** Date d'expiration du token (en ms), utilisée pour la liste noire. */
    public long getExpirationTime(String token) {
        return parseClaims(token).getExpiration().getTime();
    }

    private Claims parseClaims(String token) {
        return Jwts.parser()
                .verifyWith(signingKey)
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }
}
