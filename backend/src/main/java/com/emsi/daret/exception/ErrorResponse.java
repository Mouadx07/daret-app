package com.emsi.daret.exception;

import java.time.LocalDateTime;
import java.util.Map;

public record ErrorResponse(String code, String message, Map<String, String> details, LocalDateTime timestamp) {
    public static ErrorResponse of(String code, String message) {
        return new ErrorResponse(code, message, Map.of(), LocalDateTime.now());
    }
}
