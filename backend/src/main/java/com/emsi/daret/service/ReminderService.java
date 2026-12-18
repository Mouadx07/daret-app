package com.emsi.daret.service;

import com.emsi.daret.entity.Contribution;
import com.emsi.daret.entity.User;
import com.emsi.daret.enums.CycleStatus;
import com.emsi.daret.enums.NotificationType;
import com.emsi.daret.enums.PaymentStatus;
import com.emsi.daret.repository.ContributionRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class ReminderService {
    private final ContributionRepository contributionRepository;
    private final NotificationService notificationService;
    private final ScoreService scoreService;

    /** Passe les cotisations échues en « en retard » et recalcule les scores concernés. */
    @Transactional
    public int markOverdueAndRecomputeScores() {
        List<Contribution> overdue = contributionRepository.findOverdue(
                List.of(PaymentStatus.EN_ATTENTE, PaymentStatus.EN_RETARD), CycleStatus.EN_COURS, LocalDate.now());
        Map<Long, User> users = new HashMap<>();
        for (Contribution c : overdue) {
            c.setStatut(PaymentStatus.EN_RETARD);
            User u = c.getMembership().getUser();
            users.putIfAbsent(u.getId(), u);
        }
        contributionRepository.saveAll(overdue);
        users.values().forEach(scoreService::recompute);
        return overdue.size();
    }

    /** Rappels à J-3, J-1 et jour J avant l'échéance. */
    @Transactional
    public int sendReminders() {
        LocalDate today = LocalDate.now();
        int sent = 0;
        for (int days : new int[]{3, 1, 0}) {
            String quand = days == 0 ? "aujourd'hui" : days == 1 ? "demain" : "dans 3 jours";
            List<Contribution> due = contributionRepository.findDueOn(
                    PaymentStatus.EN_ATTENTE, CycleStatus.EN_COURS, today.plusDays(days));
            for (Contribution c : due) {
                notificationService.send(c.getMembership().getUser(), NotificationType.RAPPEL_ECHEANCE,
                        "Rappel : votre cotisation de " + c.getMontant() + " MAD pour « "
                                + c.getCycle().getDaret().getNom() + " » est due " + quand + ".", c.getCycle().getDaret());
                sent++;
            }
        }
        return sent;
    }
}
