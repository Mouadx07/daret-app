package com.emsi.daret.controller;

import com.emsi.daret.dto.NotificationResponse;
import com.emsi.daret.dto.PageResponse;
import com.emsi.daret.service.NotificationService;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@Tag(name = "Notifications")
@RestController
@RequestMapping("/api/v1/notifications")
@RequiredArgsConstructor
public class NotificationController {
    private final NotificationService notificationService;

    @GetMapping
    public PageResponse<NotificationResponse> list(Authentication auth,
                                                   @RequestParam(required = false) Boolean lue,
                                                   @RequestParam(defaultValue = "0") int page,
                                                   @RequestParam(defaultValue = "20") int size) {
        return notificationService.list(auth.getName(), lue, page, size);
    }

    @PutMapping("/{id}/read")
    public NotificationResponse read(Authentication auth, @PathVariable Long id) {
        return notificationService.markRead(auth.getName(), id);
    }
}
