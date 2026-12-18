package com.emsi.daret.dto;

import java.math.BigDecimal;

public record AdminStatsResponse(long utilisateurs, long utilisateursSuspendus, long darets, long daretsEnCours,
                                 BigDecimal volumeCotisationsSimulees) {
}
