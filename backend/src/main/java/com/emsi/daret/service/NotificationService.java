package com.emsi.daret.service;

import com.emsi.daret.dto.NotificationResponse;
import com.emsi.daret.dto.PageResponse;
import com.emsi.daret.entity.Daret;
import com.emsi.daret.entity.Notification;
import com.emsi.daret.entity.User;
import com.emsi.daret.enums.NotificationType;
import com.emsi.daret.exception.ApiException;
import com.emsi.daret.repository.NotificationRepository;
import com.emsi.daret.util.Pagination;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class NotificationService {
    private final NotificationRepository notificationRepository;
    private final UserLookup userLookup;

    @Transactional
    public void send(User user, NotificationType type, String message) {
        send(user, type, message, null);
    }

    /** Notification liée à une daret : l'application peut ouvrir directement son détail. */
    @Transactional
    public void send(User user, NotificationType type, String message, Daret daret) {
        String text = message.length() > 500 ? message.substring(0, 500) : message;
        notificationRepository.save(Notification.builder().user(user).type(type).message(text).daret(daret).build());
    }

    @Transactional(readOnly = true)
    public PageResponse<NotificationResponse> list(String email, Boolean lue, int page, int size) {
        User user = userLookup.byEmail(email);
        var pageable = Pagination.of(page, size, Sort.by("dateEnvoi").descending());
        Page<Notification> result = lue == null
                ? notificationRepository.findByUser_Id(user.getId(), pageable)
                : notificationRepository.findByUser_IdAndLue(user.getId(), lue, pageable);
        return PageResponse.from(result.map(this::toResponse));
    }

    @Transactional
    public NotificationResponse markRead(String email, Long id) {
        User user = userLookup.byEmail(email);
        Notification n = notificationRepository.findById(id)
                .filter(x -> x.getUser().getId().equals(user.getId()))
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "NOTIFICATION_NOT_FOUND", "Notification introuvable"));
        n.setLue(true);
        return toResponse(notificationRepository.save(n));
    }

    private NotificationResponse toResponse(Notification n) {
        return new NotificationResponse(n.getId(), n.getMessage(), n.getType(), n.isLue(), n.getDateEnvoi(),
                n.getDaret() != null ? n.getDaret().getId() : null);
    }
}
