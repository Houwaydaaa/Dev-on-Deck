package com.devondeck.dto;

import java.time.LocalDateTime;
import com.devondeck.entity.*;

public record MessageResponse(
        Long id, Long expediteurId, String expediteurNom,
        Long destinataireId, String destinataireNom, String contenu,
        boolean lue, LocalDateTime dateCreation
) {
    public static String nom(Utilisateur utilisateur) {
        if (utilisateur instanceof Developpeur d) return d.getPrenom() + " " + d.getNom();
        if (utilisateur instanceof Organisation o) return o.getNomOrganisation();
        return "Utilisateur";
    }

    public static MessageResponse de(Message m) {
        return new MessageResponse(m.getId(), m.getExpediteur().getId(),
                nom(m.getExpediteur()), m.getDestinataire().getId(),
                nom(m.getDestinataire()), m.getContenu(), m.isLue(),
                m.getDateCreation());
    }
}
