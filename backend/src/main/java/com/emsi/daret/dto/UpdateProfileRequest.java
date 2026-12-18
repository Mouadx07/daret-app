package com.emsi.daret.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

public record UpdateProfileRequest(
        @NotBlank(message = "Le nom est obligatoire") @Size(max = 100) String nom,
        @Pattern(regexp = "^$|^[+0-9 ]{8,15}$", message = "Numéro de téléphone invalide") String telephone) {
}
