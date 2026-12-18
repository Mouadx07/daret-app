package com.emsi.daret.dto;

import com.emsi.daret.enums.PaymentStatus;

import java.math.BigDecimal;
import java.time.LocalDate;

public record NextDue(Long daretId, String daretNom, Long cycleId, LocalDate dateEcheance, BigDecimal montant,
                      PaymentStatus statut) {
}
