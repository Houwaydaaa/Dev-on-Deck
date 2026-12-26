package com.devondeck.entity;

/**
 * États possibles d'un compte utilisateur.
 *
 * ACTIF : le compte peut utiliser l'application.
 * SUSPENDU : le compte ne peut plus se connecter ni utiliser son JWT.
 */
public enum StatutCompte {
    ACTIF,
    SUSPENDU
}