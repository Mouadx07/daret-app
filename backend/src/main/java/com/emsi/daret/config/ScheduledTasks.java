package com.emsi.daret.config;

import com.emsi.daret.service.ReminderService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Slf4j
@Component
@RequiredArgsConstructor
public class ScheduledTasks {
    private final ReminderService reminderService;

    /** Tous les jours à 8h (heure du Maroc) : retards puis rappels d'échéance. */
    @Scheduled(cron = "0 0 8 * * *", zone = "Africa/Casablanca")
    public void daily() {
        int late = reminderService.markOverdueAndRecomputeScores();
        int reminders = reminderService.sendReminders();
        log.info("Tâche quotidienne : {} cotisation(s) en retard, {} rappel(s) envoyé(s)", late, reminders);
    }
}
