package com.emsi.daret.dto;

import java.math.BigDecimal;
import java.time.LocalDateTime;

public record ReceiptResponse(String codeRecu, boolean valide, String daretNom, int cycleNumero, String membreNom,
                              BigDecimal montant, LocalDateTime datePaiement) {
}
