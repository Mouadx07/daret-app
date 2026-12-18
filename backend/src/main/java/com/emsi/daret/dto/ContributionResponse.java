package com.emsi.daret.dto;

import com.emsi.daret.enums.PaymentStatus;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

public record ContributionResponse(Long id, Long cycleId, int cycleNumero, Long daretId, String daretNom,
                                   LocalDate dateEcheance, BigDecimal montant, LocalDateTime datePaiement,
                                   String codeRecu, PaymentStatus statut) {
}
