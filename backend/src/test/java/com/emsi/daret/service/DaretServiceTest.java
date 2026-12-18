package com.emsi.daret.service;

import com.emsi.daret.enums.Periodicite;
import org.junit.jupiter.api.Test;

import java.time.LocalDate;

import static org.junit.jupiter.api.Assertions.assertEquals;

class DaretServiceTest {
    private static final LocalDate DEBUT = LocalDate.of(2027, 1, 31);

    @Test
    void premierTourEstALaDateDeDebut() {
        assertEquals(DEBUT, DaretService.echeance(DEBUT, Periodicite.MENSUELLE, 0));
    }

    @Test
    void hebdomadaireAjouteUneSemaineParTour() {
        assertEquals(DEBUT.plusWeeks(3), DaretService.echeance(DEBUT, Periodicite.HEBDOMADAIRE, 3));
    }

    @Test
    void quinzaineAjouteDeuxSemainesParTour() {
        assertEquals(DEBUT.plusWeeks(4), DaretService.echeance(DEBUT, Periodicite.QUINZAINE, 2));
    }

    @Test
    void mensuelAjouteUnMoisParTour() {
        assertEquals(LocalDate.of(2027, 2, 28), DaretService.echeance(DEBUT, Periodicite.MENSUELLE, 1));
    }
}
