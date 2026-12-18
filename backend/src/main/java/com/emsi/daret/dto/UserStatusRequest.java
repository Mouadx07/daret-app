package com.emsi.daret.dto;

import com.emsi.daret.enums.UserStatus;
import jakarta.validation.constraints.NotNull;

public record UserStatusRequest(@NotNull(message = "Le statut est obligatoire") UserStatus statut) {
}
