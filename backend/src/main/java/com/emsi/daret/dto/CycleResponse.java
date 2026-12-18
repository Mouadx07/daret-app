package com.emsi.daret.dto;

import com.emsi.daret.enums.CycleStatus;

import java.math.BigDecimal;
import java.time.LocalDate;

public record CycleResponse(Long id, int numero, LocalDate dateEcheance, BigDecimal cagnotte, CycleStatus statut,
                            Long beneficiaireMembershipId, String beneficiaireNom,
                            long cotisationsPayees, long cotisationsTotal) {
}
