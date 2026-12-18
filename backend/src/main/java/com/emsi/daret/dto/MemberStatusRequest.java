package com.emsi.daret.dto;

import com.emsi.daret.enums.MemberStatus;
import jakarta.validation.constraints.NotNull;

public record MemberStatusRequest(@NotNull(message = "Le statut est obligatoire") MemberStatus statut) {
}
