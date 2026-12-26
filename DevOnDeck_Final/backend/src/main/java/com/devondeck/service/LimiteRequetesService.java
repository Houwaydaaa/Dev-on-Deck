package com.devondeck.service;

import com.devondeck.exception.LimiteRequetesException;
import org.springframework.stereotype.Service;
import java.util.HashMap;
import java.util.Map;

@Service
public class LimiteRequetesService {
    private record Compteur(int nombre, long expiration) {}
    private final Map<String, Compteur> compteurs = new HashMap<>();

    public synchronized void verifier(String cle, int maximum, long dureeMs) {
        long maintenant = System.currentTimeMillis();
        compteurs.entrySet().removeIf(e -> e.getValue().expiration() <= maintenant);
        Compteur compteur = compteurs.get(cle);
        if (compteur == null && compteurs.size() >= 10000) {
            throw new LimiteRequetesException("Trop de requêtes. Réessayez plus tard.");
        }
        if (compteur != null && compteur.nombre() >= maximum) {
            throw new LimiteRequetesException("Trop de tentatives. Réessayez plus tard.");
        }
        compteurs.put(cle, compteur == null
                ? new Compteur(1, maintenant + dureeMs)
                : new Compteur(compteur.nombre() + 1, compteur.expiration()));
    }

    public synchronized void reinitialiser(String cle) {
        compteurs.remove(cle);
    }
}
