
package com.devondeck.controller;

import java.util.List;

import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import com.devondeck.dto.NotificationResponse;
import com.devondeck.dto.EnvoyerNotificationRequest;
import jakarta.validation.Valid;
import com.devondeck.service.NotificationService;

@RestController
@RequestMapping("/api/notifications")
public class NotificationController {

    private final NotificationService notificationService;

    public NotificationController(NotificationService notificationService) {
        this.notificationService = notificationService;
    }

    @PostMapping
    public void envoyer(@Valid @RequestBody EnvoyerNotificationRequest request,
                        Authentication authentication) {
        notificationService.envoyer(authentication.getName(), request);
    }

    @GetMapping
    public List<NotificationResponse> mesNotifications(
            Authentication authentication) {
        return notificationService.mesNotifications(
                authentication.getName()
        );
    }

    @GetMapping("/non-lues/count")
    public long nombreNonLues(Authentication authentication) {
        return notificationService.nombreNonLues(
                authentication.getName()
        );
    }

    @PatchMapping("/{id}/lue")
    public NotificationResponse marquerCommeLue(
            @PathVariable Long id,
            Authentication authentication) {
        return notificationService.marquerCommeLue(
                id,
                authentication.getName()
        );
    }

    @PatchMapping("/lire-tout")
    public void marquerToutesCommeLues(Authentication authentication) {
        notificationService.marquerToutesCommeLues(
                authentication.getName()
        );
    }
}
