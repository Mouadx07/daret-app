package com.emsi.daret.service;

import com.emsi.daret.dto.NotificationResponse;
import com.emsi.daret.entity.Daret;
import com.emsi.daret.entity.Notification;
import com.emsi.daret.entity.User;
import com.emsi.daret.enums.NotificationType;
import com.emsi.daret.repository.NotificationRepository;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.data.domain.PageImpl;

import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.*;

class NotificationServiceTest {
    private final NotificationRepository repository = mock(NotificationRepository.class);
    private final UserLookup userLookup = mock(UserLookup.class);
    private final NotificationService service = new NotificationService(repository, userLookup);

    private final User salma = User.builder().id(7L).email("salma@exemple.ma").build();
    private final Daret daret = Daret.builder().id(10L).nom("Famille Bennani").build();

    @Test
    void notificationLieeAUneDaret() {
        service.send(salma, NotificationType.ORDRE_FIXE, "Ordre fixé", daret);

        ArgumentCaptor<Notification> saved = ArgumentCaptor.forClass(Notification.class);
        verify(repository).save(saved.capture());
        assertSame(daret, saved.getValue().getDaret());
        assertEquals(NotificationType.ORDRE_FIXE, saved.getValue().getType());
    }

    @Test
    void notificationGeneraleSansDaret() {
        service.send(salma, NotificationType.INVITATION, "x".repeat(600));

        ArgumentCaptor<Notification> saved = ArgumentCaptor.forClass(Notification.class);
        verify(repository).save(saved.capture());
        assertNull(saved.getValue().getDaret());
        assertEquals(500, saved.getValue().getMessage().length());
    }

    @Test
    void laReponseContientLIdentifiantDeLaDaret() {
        when(userLookup.byEmail("salma@exemple.ma")).thenReturn(salma);
        Notification liee = Notification.builder().id(1L).user(salma).type(NotificationType.VOTRE_TOUR)
                .message("Votre tour").daret(daret).build();
        Notification generale = Notification.builder().id(2L).user(salma).type(NotificationType.INVITATION)
                .message("Bienvenue").build();
        when(repository.findByUser_Id(eq(7L), any())).thenReturn(new PageImpl<>(List.of(liee, generale)));

        List<NotificationResponse> items = service.list("salma@exemple.ma", null, 0, 20).content();

        assertEquals(10L, items.get(0).daretId());
        assertNull(items.get(1).daretId());
    }
}
