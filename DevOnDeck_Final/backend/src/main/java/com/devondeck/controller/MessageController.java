package com.devondeck.controller;

import com.devondeck.dto.*;
import com.devondeck.service.MessageService;
import jakarta.validation.Valid;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/messages")
public class MessageController {
    private final MessageService messageService;

    public MessageController(MessageService messageService) {
        this.messageService = messageService;
    }

    @PostMapping
    public MessageResponse envoyer(@Valid @RequestBody MessageRequest request, Authentication auth) {
        return messageService.envoyer(auth.getName(), request);
    }

    @GetMapping
    public List<MessageResponse> mesMessages(Authentication auth) {
        return messageService.mesMessages(auth.getName());
    }

    @PatchMapping("/{id}/lue")
    public MessageResponse lire(@PathVariable Long id, Authentication auth) {
        return messageService.lire(auth.getName(), id);
    }
}
