package com.devondeck.service;

import java.util.concurrent.ConcurrentHashMap;

import org.springframework.stereotype.Service;

/**
 * Liste noire des tokens révoqués (déconnexion).
 * Stockée en mémoire : elle est PERDUE au redémarrage du serveur, et non
 * partagée entre plusieurs instances. Pour la production, utiliser Redis ou
 * la base de données.
 */
@Service
public class TokenBlacklistService {

    // token -> date d'expiration (ms). Au-delà, le token est de toute façon
    // refusé par la vérification JWT.
    private final ConcurrentHashMap<String, Long> revokedTokens = new ConcurrentHashMap<>();

    public void revokeToken(String token, long expirationTime) {
        // CORRECTION (fuite mémoire) : un token n'était supprimé que s'il était
        // re-testé après expiration, sinon il restait indéfiniment. On purge
        // maintenant les entrées expirées à chaque nouvelle révocation.
        long now = System.currentTimeMillis();
        revokedTokens.values().removeIf(exp -> exp <= now);

        revokedTokens.put(token, expirationTime);
    }

    public boolean isTokenRevoked(String token) {
        Long expirationTime = revokedTokens.get(token);

        if (expirationTime == null) {
            return false;
        }

        if (System.currentTimeMillis() >= expirationTime) {
            revokedTokens.remove(token);
            return false;
        }

        return true;
    }
}
