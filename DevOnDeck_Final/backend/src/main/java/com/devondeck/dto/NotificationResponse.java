
package com.devondeck.dto;

import java.time.LocalDateTime;

import com.devondeck.entity.Notification;

public record NotificationResponse(
        Long id,
        String titre,
        String message,
        String type,
        boolean lue,
        LocalDateTime dateCreation
) {
    public static NotificationResponse de(Notification notification) {
        return new NotificationResponse(
                notification.getId(),
                notification.getTitre(),
                notification.getMessage(),
                notification.getType(),
                notification.isLue(),
                notification.getDateCreation()
        );
    }
}
