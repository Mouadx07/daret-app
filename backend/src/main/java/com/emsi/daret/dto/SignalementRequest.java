package com.emsi.daret.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record SignalementRequest(
        @NotNull(message = "Daret obligatoire") Long daretId,
        @NotBlank(message = "Le motif est obligatoire") @Size(max = 500) String motif) {
}
