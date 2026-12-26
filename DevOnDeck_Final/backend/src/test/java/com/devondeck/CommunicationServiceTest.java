package com.devondeck;

import com.devondeck.dto.*;
import com.devondeck.entity.*;
import com.devondeck.exception.*;
import com.devondeck.repository.*;
import com.devondeck.service.*;
import org.junit.jupiter.api.Test;
import java.util.Collections;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

class CommunicationServiceTest {
    private final MessageRepository messages = mock(MessageRepository.class);
    private final UtilisateurRepository utilisateurs = mock(UtilisateurRepository.class);
    private final AuthService auth = mock(AuthService.class);
    private final NotificationService notifications = mock(NotificationService.class);
    private final MessageService service = new MessageService(messages, utilisateurs, auth, notifications);

    private Utilisateur utilisateur(long id, Role role) {
        Utilisateur u = new Utilisateur();
        u.setId(id);
        u.setRole(role);
        u.setEmail("compte" + id + "@example.org");
        return u;
    }

    @Test
    void une_organisation_envoie_un_message_au_developpeur() {
        Utilisateur org = utilisateur(1, Role.ORGANISATION);
        Utilisateur dev = utilisateur(2, Role.DEVELOPPEUR);
        when(auth.parEmail(org.getEmail())).thenReturn(org);
        when(utilisateurs.findById(2L)).thenReturn(Optional.of(dev));
        when(messages.save(any(Message.class))).thenAnswer(i -> i.getArgument(0));
        MessageResponse resultat = service.envoyer(org.getEmail(), new MessageRequest(2L, "Bonjour"));
        assertEquals(2L, resultat.destinataireId());
        assertEquals("Bonjour", resultat.contenu());
        assertFalse(resultat.lue());
        verify(notifications).creerPourEmail(eq(dev.getEmail()), anyString(), anyString(), eq("MESSAGE"));
    }

    @Test
    void un_developpeur_ne_peut_pas_contacter_un_autre_developpeur() {
        Utilisateur dev = utilisateur(1, Role.DEVELOPPEUR);
        when(auth.parEmail(dev.getEmail())).thenReturn(dev);
        when(utilisateurs.findById(2L)).thenReturn(Optional.of(utilisateur(2, Role.DEVELOPPEUR)));
        assertThrows(AccesRefuseException.class,
                () -> service.envoyer(dev.getEmail(), new MessageRequest(2L, "Bonjour")));
        verify(messages, never()).save(any());
    }

    @Test
    void une_lecture_est_limitee_au_destinataire() {
        when(auth.parEmail("tiers@example.org")).thenReturn(utilisateur(3, Role.DEVELOPPEUR));
        when(messages.findByIdAndDestinataire_Id(1L, 3L)).thenReturn(Optional.empty());
        assertThrows(RessourceIntrouvableException.class,
                () -> service.lire("tiers@example.org", 1L));
    }

    @Test
    void seuls_les_messages_du_compte_sont_recuperes() {
        when(auth.parEmail("dev@example.org")).thenReturn(utilisateur(2, Role.DEVELOPPEUR));
        when(messages.findByExpediteur_IdOrDestinataire_IdOrderByDateCreationAsc(2L, 2L))
                .thenReturn(Collections.emptyList());
        assertTrue(service.mesMessages("dev@example.org").isEmpty());
        verify(messages).findByExpediteur_IdOrDestinataire_IdOrderByDateCreationAsc(2L, 2L);
    }

    @Test
    void blocage_apres_le_nombre_de_tentatives_autorise() {
        LimiteRequetesService limite = new LimiteRequetesService();
        for (int i = 0; i < 5; i++) limite.verifier("login:test", 5, 60_000);
        assertThrows(LimiteRequetesException.class, () -> limite.verifier("login:test", 5, 60_000));
        limite.reinitialiser("login:test");
        assertDoesNotThrow(() -> limite.verifier("login:test", 5, 60_000));
    }

    @Test
    void deux_jetons_generes_sont_distincts() {
        JwtService jwt = new JwtService("01234567890123456789012345678901");
        assertNotEquals(jwt.generateToken("dev@example.org", "DEVELOPPEUR"),
                        jwt.generateToken("dev@example.org", "DEVELOPPEUR"));
    }
}
