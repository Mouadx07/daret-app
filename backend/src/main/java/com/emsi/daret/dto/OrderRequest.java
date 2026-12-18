package com.emsi.daret.dto;

import jakarta.validation.constraints.NotEmpty;

import java.util.List;

public record OrderRequest(@NotEmpty(message = "L'ordre est obligatoire") List<Long> membershipIds) {
}
