package com.emsi.daret.service;

import com.emsi.daret.dto.DaretResponse;
import com.emsi.daret.entity.Cycle;
import com.emsi.daret.entity.Daret;
import com.emsi.daret.entity.Membership;
import com.emsi.daret.entity.User;
import com.emsi.daret.enums.*;
import com.emsi.daret.repository.*;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.Mockito.*;

class DaretResponseTest {
    private final DaretRepository daretRepository = mock(DaretRepository.class);
    private final MembershipRepository membershipRepository = mock(MembershipRepository.class);
    private final CycleRepository cycleRepository = mock(CycleRepository.class);
    private final DaretService service = new DaretService(daretRepository, membershipRepository, cycleRepository,
            mock(ContributionRepository.class), mock(UserLookup.class), mock(NotificationService.class));

    private final User organisateur = User.builder().id(1L).nom("Karim Bennani").build();
    private final User salma = User.builder().id(7L).nom("Salma Bennani").build();
    private Daret daret;

    @BeforeEach
    void setUp() {
        daret = Daret.builder().id(10L).nom("Famille Bennani").montant(new BigDecimal("500"))
                .periodicite(Periodicite.MENSUELLE).dateDebut(LocalDate.of(2026, 10, 15)).nombreMembres(10)
                .codeInvitation("FAMBENNA").statut(DaretStatus.EN_COURS).organisateur(organisateur).build();
        when(membershipRepository.countByDaret_IdAndStatutIn(anyLong(), any())).thenReturn(10L);
    }

    @Test
    void tourActuelEtPositionDeLUtilisateur() {
        when(cycleRepository.findFirstByDaret_IdAndStatut(10L, CycleStatus.EN_COURS))
                .thenReturn(Optional.of(Cycle.builder().numero(4).build()));
        when(membershipRepository.findByUser_IdAndDaret_Id(7L, 10L))
                .thenReturn(Optional.of(Membership.builder().ordrePassage(7).statut(MemberStatus.ACTIF).build()));

        DaretResponse r = service.toResponse(daret, salma);

        assertEquals(4, r.tourActuel());
        assertEquals(7, r.maPosition());
        assertEquals(MemberStatus.ACTIF, r.monStatut());
    }

    @Test
    void daretOuverteSansTourNiPosition() {
        daret.setStatut(DaretStatus.OUVERTE);
        when(membershipRepository.findByUser_IdAndDaret_Id(7L, 10L))
                .thenReturn(Optional.of(Membership.builder().statut(MemberStatus.ACTIF).build()));

        DaretResponse r = service.toResponse(daret, salma);

        assertNull(r.tourActuel());
        assertNull(r.maPosition());
        verify(cycleRepository, never()).findFirstByDaret_IdAndStatut(anyLong(), any());
    }

    @Test
    void membreAyantQuitteNaPasDePosition() {
        when(cycleRepository.findFirstByDaret_IdAndStatut(10L, CycleStatus.EN_COURS)).thenReturn(Optional.empty());
        when(membershipRepository.findByUser_IdAndDaret_Id(7L, 10L))
                .thenReturn(Optional.of(Membership.builder().ordrePassage(3).statut(MemberStatus.QUITTE).build()));

        DaretResponse r = service.toResponse(daret, salma);

        assertNull(r.maPosition());
        assertNull(r.monStatut());
    }

    @Test
    void demandeEnAttenteVisibleDansLaReponse() {
        daret.setStatut(DaretStatus.OUVERTE);
        when(membershipRepository.findByUser_IdAndDaret_Id(7L, 10L))
                .thenReturn(Optional.of(Membership.builder().statut(MemberStatus.EN_ATTENTE).build()));

        assertEquals(MemberStatus.EN_ATTENTE, service.toResponse(daret, salma).monStatut());
    }

    @Test
    void vueAdministrateurSansPosition() {
        when(cycleRepository.findFirstByDaret_IdAndStatut(10L, CycleStatus.EN_COURS))
                .thenReturn(Optional.of(Cycle.builder().numero(2).build()));

        DaretResponse r = service.toResponse(daret, null);

        assertEquals(2, r.tourActuel());
        assertNull(r.maPosition());
        assertNull(r.monStatut());
    }
}
