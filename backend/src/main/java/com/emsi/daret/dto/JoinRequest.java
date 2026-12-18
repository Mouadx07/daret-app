package com.emsi.daret.dto;

import jakarta.validation.constraints.NotBlank;

public record JoinRequest(@NotBlank(message = "Le code d'invitation est obligatoire") String code) {
}
