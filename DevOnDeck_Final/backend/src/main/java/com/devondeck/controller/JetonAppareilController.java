
package com.devondeck.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import com.devondeck.dto.JetonAppareilRequest;
import com.devondeck.service.JetonAppareilService;

import jakarta.validation.Valid;

@RestController
@RequestMapping("/api/appareils")
public class JetonAppareilController {

    private final JetonAppareilService jetonService;

    public JetonAppareilController(JetonAppareilService jetonService) {
        this.jetonService = jetonService;
    }

    @PostMapping("/token")
    public ResponseEntity<Void> enregistrer(
            @Valid @RequestBody JetonAppareilRequest request,
            Authentication authentication) {

        jetonService.enregistrer(authentication.getName(), request);

        return ResponseEntity.ok().build();
    }

    @DeleteMapping("/token")
    public ResponseEntity<Void> supprimer(
            @RequestParam String token,
            Authentication authentication) {

        jetonService.supprimer(authentication.getName(), token);

        return ResponseEntity.noContent().build();
    }
}