
package com.devondeck.entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(
    name = "jeton_appareil",
    uniqueConstraints = {
        @UniqueConstraint(
            name = "uk_jeton_appareil_token",
            columnNames = "token"
        )
    }
)
public class JetonAppareil {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 500)
    private String token;

    @Column(length = 30)
    private String plateforme;

    @Column(name = "date_mise_a_jour", nullable = false)
    private LocalDateTime dateMiseAJour = LocalDateTime.now();

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "utilisateur_id", nullable = false)
    private Utilisateur utilisateur;

    @PrePersist
    @PreUpdate
    public void actualiserDate() {
        dateMiseAJour = LocalDateTime.now();
    }

    public Long getId() {
        return id;
    }

    public String getToken() {
        return token;
    }

    public void setToken(String token) {
        this.token = token;
    }

    public String getPlateforme() {
        return plateforme;
    }

    public void setPlateforme(String plateforme) {
        this.plateforme = plateforme;
    }

    public LocalDateTime getDateMiseAJour() {
        return dateMiseAJour;
    }

    public Utilisateur getUtilisateur() {
        return utilisateur;
    }

    public void setUtilisateur(Utilisateur utilisateur) {
        this.utilisateur = utilisateur;
    }
}
