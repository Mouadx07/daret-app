package com.emsi.daret.dto;

import java.math.BigDecimal;

public record DashboardResponse(double scoreFiabilite, long daretsActives, BigDecimal totalCotise,
                                long cotisationsEnAttente, NextDue prochaineEcheance) {
}
