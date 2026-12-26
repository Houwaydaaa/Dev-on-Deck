package com.devondeck.controller;

import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.devondeck.dto.ClassementMatchingResponse;
import com.devondeck.dto.MatchingResponse;
import com.devondeck.service.MatchingService;

/** Matching profils / offres : réservé aux organisations (règle dans SecurityConfig). */
@RestController
@RequestMapping("/api/matching")
public class MatchingController {

    private final MatchingService matchingService;

    public MatchingController(MatchingService matchingService) {
        this.matchingService = matchingService;
    }

    /** US-26 : GET /api/matching?offre=1&developpeur=2 */
    @GetMapping
    public MatchingResponse calculer(
            @RequestParam(required = false) Long offre,
            @RequestParam(required = false) Long developpeur,
            Authentication authentication) {
        return matchingService.calculer(authentication.getName(), offre, developpeur);
    }

    /** US-27 : GET /api/matching/classement?offre=1 */
    @GetMapping("/classement")
    public ClassementMatchingResponse classer(
            @RequestParam(required = false) Long offre,
            Authentication authentication) {
        return matchingService.classer(authentication.getName(), offre);
    }
}
