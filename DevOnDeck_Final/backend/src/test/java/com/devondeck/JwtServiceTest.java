package com.devondeck;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.junit.jupiter.api.Assertions.assertThrows;

import org.junit.jupiter.api.Test;

import com.devondeck.service.AuthService;
import com.devondeck.service.JwtService;
import com.devondeck.service.TokenBlacklistService;

/** Tests unitaires : ne demandent ni PostgreSQL ni variables d'environnement. */
class JwtServiceTest {

    private static final String SECRET = "0123456789abcdef0123456789abcdef";

    @Test
    void le_token_contient_l_email_et_est_valide() {
        JwtService jwt = new JwtService(SECRET);
        String token = jwt.generateToken("dev@example.org", "DEVELOPPEUR");

        assertEquals("dev@example.org", jwt.extractEmail(token));
        assertTrue(jwt.isTokenValid(token, "dev@example.org"));
        assertFalse(jwt.isTokenValid(token, "autre@example.org"));
        assertTrue(jwt.getExpirationTime(token) > System.currentTimeMillis());
    }

    @Test
    void un_token_signe_avec_une_autre_cle_est_refuse() {
        String token = new JwtService(SECRET).generateToken("dev@example.org", "DEVELOPPEUR");
        JwtService autre = new JwtService("ffffffffffffffffffffffffffffffff");

        assertFalse(autre.isTokenValid(token, "dev@example.org"));
    }

    @Test
    void une_cle_jwt_absente_est_refusee() {
        assertThrows(
            IllegalStateException.class,
            () -> new JwtService("")
        );
    }

    @Test
    void une_cle_jwt_trop_courte_est_refusee() {
        assertThrows(
            IllegalStateException.class,
            () -> new JwtService("cle-trop-courte")
        );
    }

    @Test
    void un_token_revoque_est_refuse_jusqu_a_son_expiration() {
        TokenBlacklistService liste = new TokenBlacklistService();
        liste.revokeToken("abc", System.currentTimeMillis() + 60_000);

        assertTrue(liste.isTokenRevoked("abc"));
        assertFalse(liste.isTokenRevoked("autre"));
    }

    @Test
    void l_email_est_normalise() {
        assertEquals("sara@mail.com", AuthService.normaliserEmail("  Sara@Mail.COM "));
    }
}
