package com.emsi.daret.service;

import com.emsi.daret.entity.Daret;
import com.emsi.daret.entity.Membership;
import com.emsi.daret.entity.User;
import com.emsi.daret.enums.DaretStatus;
import com.emsi.daret.enums.MemberStatus;
import com.emsi.daret.enums.NotificationType;
import com.emsi.daret.exception.ApiException;
import com.emsi.daret.repository.*;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.contains;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.*;

/** Départ d'un membre : annulation de demande, départ volontaire, retrait par l'organisateur. */
class MembershipExitTest {
    private final DaretRepository daretRepository = mock(DaretRepository.class);
    private final MembershipRepository membershipRepository = mock(MembershipRepository.class);
    private final UserLookup userLookup = mock(UserLookup.class);
    private final NotificationService notificationService = mock(NotificationService.class);
    private final DaretService service = new DaretService(daretRepository, membershipRepository,
            mock(CycleRepository.class), mock(ContributionRepository.class), userLookup, notificationService);

    private final User organisateur = User.builder().id(1L).nom("Karim").email("karim@test.ma").build();
    private final User salma = User.builder().id(7L).nom("Salma").email("salma@test.ma").build();
    private Daret daret;

    @BeforeEach
    void setUp() {
        daret = Daret.builder().id(10L).nom("Famille").statut(DaretStatus.OUVERTE).organisateur(organisateur).build();
        when(daretRepository.findById(10L)).thenReturn(Optional.of(daret));
        when(userLookup.byEmail("karim@test.ma")).thenReturn(organisateur);
        when(userLookup.byEmail("salma@test.ma")).thenReturn(salma);
    }

    private Membership membership(MemberStatus statut) {
        Membership m = Membership.builder().id(5L).user(salma).daret(daret).statut(statut).build();
        when(membershipRepository.findByUser_IdAndDaret_Id(7L, 10L)).thenReturn(Optional.of(m));
        when(membershipRepository.findById(5L)).thenReturn(Optional.of(m));
        return m;
    }

    @Test
    void annulerSaDemandePrevientLOrganisateur() {
        Membership m = membership(MemberStatus.EN_ATTENTE);

        service.leave("salma@test.ma", 10L);

        assertEquals(MemberStatus.QUITTE, m.getStatut());
        verify(notificationService).send(eq(organisateur), eq(NotificationType.INVITATION),
                contains("a annulé sa demande"), eq(daret));
    }

    @Test
    void quitterLaDaretPrevientLOrganisateur() {
        Membership m = membership(MemberStatus.ACTIF);

        service.leave("salma@test.ma", 10L);

        assertEquals(MemberStatus.QUITTE, m.getStatut());
        verify(notificationService).send(eq(organisateur), eq(NotificationType.INVITATION), contains("a quitté"), eq(daret));
    }

    @Test
    void retraitParLOrganisateurPrevientLeMembre() {
        Membership m = membership(MemberStatus.ACTIF);

        service.removeMember("karim@test.ma", 10L, 5L);

        assertEquals(MemberStatus.QUITTE, m.getStatut());
        verify(notificationService).send(eq(salma), eq(NotificationType.INVITATION), contains("retiré"));
    }

    @Test
    void impossibleDeQuitterUneDaretDemarree() {
        daret.setStatut(DaretStatus.EN_COURS);
        membership(MemberStatus.ACTIF);

        assertThrows(ApiException.class, () -> service.leave("salma@test.ma", 10L));
        verify(notificationService, never()).send(any(), any(), anyString(), any());
    }
}
