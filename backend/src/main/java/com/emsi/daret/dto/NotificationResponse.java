package com.emsi.daret.dto;

import com.emsi.daret.enums.NotificationType;

import java.time.LocalDateTime;

public record NotificationResponse(Long id, String message, NotificationType type, boolean lue, LocalDateTime dateEnvoi,
                                   Long daretId) {
}
