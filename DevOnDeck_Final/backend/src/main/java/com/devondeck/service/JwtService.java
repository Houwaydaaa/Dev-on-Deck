package com.devondeck.service;

import java.nio.charset.StandardCharsets;
import java.util.Date;
import java.util.UUID;

import javax.crypto.SecretKey;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;

/**
 * Génération et vérification des tokens JWT avec signature HMAC.
 * La clé secrète est fournie par la variable d'environnement JWT_SECRET.
 */
@Service
public class JwtService {

    /** Durée de validité d'un token : 1 heure. */
    private static final long EXPIRATION_TIME = 1000L * 60 * 60;

    private final SecretKey signingKey;

    public JwtService(@Value("${jwt.secret}") String secret) {

        // Vérifier que la clé a bien été configurée.
        if (secret == null || secret.isBlank()) {
            throw new IllegalStateException(
                "JWT_SECRET est obligatoire. Configurez une clé secrète avant de lancer le backend."
            );
        }

        // Convertir la clé en octets UTF-8.
        byte[] cle = secret.getBytes(StandardCharsets.UTF_8);

        // Vérifier que la clé contient au moins 32 octets (256 bits).
        if (cle.length < 32) {
            throw new IllegalStateException(
                "JWT_SECRET doit contenir au minimum 32 octets en UTF-8."
            );
        }

        // Construire la clé de signature.
        this.signingKey = Keys.hmacShaKeyFor(cle);
    }

    /**
     * Crée un token JWT dont le sujet est l'email.
     * Le rôle est conservé comme information complémentaire.
     */
    public String generateToken(String email, String role) {
        return Jwts.builder()
                .subject(email)
                .id(UUID.randomUUID().toString())
                .claim("role", role)
                .issuedAt(new Date())
                .expiration(new Date(System.currentTimeMillis() + EXPIRATION_TIME))
                .signWith(signingKey)
                .compact();
    }

    /** Extrait l'email du token après vérification de sa signature. */
    public String extractEmail(String token) {
        return parseClaims(token).getSubject();
    }

    /** Vérifie la validité du token et son appartenance à l'email indiqué. */
    public boolean isTokenValid(String token, String email) {
        try {
            return email != null && email.equals(extractEmail(token));
        } catch (Exception e) {
            return false;
        }
    }

    /** Retourne la date d'expiration du token en millisecondes. */
    public long getExpirationTime(String token) {
        return parseClaims(token).getExpiration().getTime();
    }

    /** Analyse et vérifie la signature du token. */
    private Claims parseClaims(String token) {
        return Jwts.parser()
                .verifyWith(signingKey)
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }
}
