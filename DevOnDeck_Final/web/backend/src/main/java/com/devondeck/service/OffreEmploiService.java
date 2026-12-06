package com.devondeck.service;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.devondeck.dto.OffreEmploiResponse;
import com.devondeck.dto.PageOffresResponse;
import com.devondeck.entity.OffreEmploi;
import com.devondeck.exception.RessourceIntrouvableException;
import com.devondeck.repository.OffreEmploiRepository;

@Service
public class OffreEmploiService {

    private static final int TAILLE_MAX = 50;

    private final OffreEmploiRepository repository;

    public OffreEmploiService(OffreEmploiRepository repository) {
        this.repository = repository;
    }

    @Transactional(readOnly = true)
    public PageOffresResponse lister(int page, int size) {
        int pageValide = Math.max(page, 0);
        int tailleValide = Math.min(Math.max(size, 1), TAILLE_MAX);
        // Les plus récentes d'abord.
        Page<OffreEmploi> resultat = repository.findAll(
                PageRequest.of(pageValide, tailleValide, Sort.by(Sort.Direction.DESC, "datePublication", "id")));
        return new PageOffresResponse(
                resultat.getContent().stream().map(OffreEmploiResponse::de).toList(),
                resultat.getNumber(),
                resultat.getSize(),
                resultat.getTotalElements(),
                resultat.getTotalPages(),
                resultat.isLast());
    }

    @Transactional(readOnly = true)
    public OffreEmploiResponse lire(Long id) {
        return repository.findById(id)
                .map(OffreEmploiResponse::de)
                .orElseThrow(() -> new RessourceIntrouvableException("Offre introuvable."));
    }
}
