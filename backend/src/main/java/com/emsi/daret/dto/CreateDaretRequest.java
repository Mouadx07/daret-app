package com.emsi.daret.dto;

import com.emsi.daret.enums.Periodicite;
import jakarta.validation.constraints.*;

import java.math.BigDecimal;
import java.time.LocalDate;

public record CreateDaretRequest(
        @NotBlank(message = "Le nom est obligatoire") @Size(max = 100) String nom,
        @NotNull(message = "Le montant est obligatoire")
        @DecimalMin(value = "50", message = "Le montant minimum est de 50 MAD")
        @DecimalMax(value = "10000", message = "Le montant maximum est de 10 000 MAD") BigDecimal montant,
        @NotNull(message = "La périodicité est obligatoire") Periodicite periodicite,
        @NotNull(message = "Le nombre de membres est obligatoire")
        @Min(value = 3, message = "Une daret compte au moins 3 membres")
        @Max(value = 20, message = "Une daret compte au plus 20 membres") Integer nombreMembres,
        @NotNull(message = "La date de début est obligatoire")
        @FutureOrPresent(message = "La date de début ne peut pas être dans le passé") LocalDate dateDebut) {
}
