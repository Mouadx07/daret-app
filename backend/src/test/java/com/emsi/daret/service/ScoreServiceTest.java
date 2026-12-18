package com.emsi.daret.service;

import com.emsi.daret.entity.Contribution;
import com.emsi.daret.entity.Cycle;
import com.emsi.daret.enums.PaymentStatus;
import org.junit.jupiter.api.Test;

import java.time.LocalDate;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;

class ScoreServiceTest {
    private static final LocalDate TODAY = LocalDate.of(2026, 12, 20);

    private Contribution paid(LocalDate echeance, LocalDate paidOn) {
        return Contribution.builder()
                .cycle(Cycle.builder().dateEcheance(echeance).build())
                .statut(PaymentStatus.PAYE)
                .datePaiement(paidOn.atTime(10, 0))
                .build();
    }

    private Contribution unpaid(LocalDate echeance) {
        return Contribution.builder()
                .cycle(Cycle.builder().dateEcheance(echeance).build())
                .statut(PaymentStatus.EN_ATTENTE)
                .build();
    }

    @Test
    void sansEcheanceLeScoreEstDe100() {
        assertEquals(100.0, ScoreService.compute(List.of(unpaid(TODAY.plusDays(5))), TODAY));
    }

    @Test
    void paiementsATempsDonnent100() {
        var list = List.of(paid(TODAY.minusDays(10), TODAY.minusDays(11)), paid(TODAY.minusDays(3), TODAY.minusDays(3)));
        assertEquals(100.0, ScoreService.compute(list, TODAY));
    }

    @Test
    void unRetardDePlusDeTroisJoursCoute5Points() {
        var list = List.of(paid(TODAY.minusDays(20), TODAY.minusDays(21)), unpaid(TODAY.minusDays(10)));
        // 1 cotisation à temps sur 2 = 50, moins 5 points de malus
        assertEquals(45.0, ScoreService.compute(list, TODAY));
    }

    @Test
    void leScoreNeDescendJamaisSousZero() {
        var list = List.of(unpaid(TODAY.minusDays(30)), unpaid(TODAY.minusDays(20)));
        assertEquals(0.0, ScoreService.compute(list, TODAY));
    }
}
