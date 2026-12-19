package com.emsi.daret.dto;

import com.emsi.daret.enums.CycleStatus;
import com.emsi.daret.enums.PaymentStatus;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

public record CycleResponse(Long id, int numero, LocalDate dateEcheance, BigDecimal cagnotte, CycleStatus statut,
                            Long beneficiaireMembershipId, String beneficiaireNom,
                            long cotisationsPayees, long cotisationsTotal,
                            List<PendingPayer> enAttente) {

    /** Membre actif dont la cotisation du tour n'est pas encore payée. */
    public record PendingPayer(Long userId, String nom, PaymentStatus statut) {
    }
}
