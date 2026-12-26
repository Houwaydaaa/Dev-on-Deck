package com.devondeck.dto;

/**
 * Données envoyées par l'administrateur pour modifier
 * le statut d'une offre.
 *
 * Valeurs autorisées :
 * - OUVERTE : offre publiée et visible.
 * - FERMEE  : offre suspendue et non disponible.
 */
public record ModifierStatutOffreRequest(String status) {
}