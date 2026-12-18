package com.emsi.daret.controller;

import com.emsi.daret.dto.*;
import com.emsi.daret.service.AdminService;
import com.emsi.daret.service.DaretService;
import com.emsi.daret.service.ReminderService;
import com.emsi.daret.service.SignalementService;
import com.emsi.daret.util.Pagination;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

@Tag(name = "Administration")
@RestController
@RequestMapping("/api/v1/admin")
@RequiredArgsConstructor
public class AdminController {
    private final AdminService adminService;
    private final DaretService daretService;
    private final ReminderService reminderService;
    private final SignalementService signalementService;

    @GetMapping("/users")
    public PageResponse<AdminUserResponse> users(@RequestParam(required = false) String q,
                                                 @RequestParam(defaultValue = "0") int page,
                                                 @RequestParam(defaultValue = "20") int size) {
        return adminService.users(q, page, size);
    }

    @PutMapping("/users/{id}/status")
    public AdminUserResponse setStatus(@PathVariable Long id, @Valid @RequestBody UserStatusRequest req) {
        return adminService.setStatus(id, req.statut());
    }

    @GetMapping("/darets")
    public PageResponse<DaretResponse> darets(@RequestParam(defaultValue = "0") int page,
                                              @RequestParam(defaultValue = "20") int size) {
        return daretService.listAll(Pagination.of(page, size, Sort.by("id").descending()));
    }

    @GetMapping("/stats")
    public AdminStatsResponse stats() {
        return adminService.stats();
    }

    @GetMapping("/reports")
    public PageResponse<SignalementResponse> reports(@RequestParam(defaultValue = "0") int page,
                                                     @RequestParam(defaultValue = "20") int size) {
        return signalementService.list(page, size);
    }

    @PutMapping("/reports/{id}/resolve")
    public SignalementResponse resolveReport(@PathVariable Long id) {
        return signalementService.resolve(id);
    }

    /** Déclenche à la demande la tâche quotidienne (retards et rappels) : pratique pour la démonstration. */
    @PostMapping("/jobs/run-daily")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void runDaily() {
        reminderService.markOverdueAndRecomputeScores();
        reminderService.sendReminders();
    }
}
