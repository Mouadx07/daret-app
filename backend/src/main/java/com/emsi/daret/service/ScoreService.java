package com.emsi.daret.service;

import com.emsi.daret.entity.Contribution;
import com.emsi.daret.entity.User;
import com.emsi.daret.enums.PaymentStatus;
import com.emsi.daret.repository.ContributionRepository;
import com.emsi.daret.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;

/**
 * Score de fiabilité = 100 x (cotisations payées à temps / cotisations échues)
 * moins 5 points par retard de plus de 3 jours, borné entre 0 et 100.
 */
@Service
@RequiredArgsConstructor
public class ScoreService {
    private final ContributionRepository contributionRepository;
    private final UserRepository userRepository;

    @Transactional
    public void recompute(User user) {
        List<Contribution> all = contributionRepository.findByMembership_User_Id(user.getId());
        user.setScoreFiabilite(compute(all, LocalDate.now()));
        userRepository.save(user);
    }

    /** Calcul pur, sans accès base : facile à tester. */
    public static double compute(List<Contribution> contributions, LocalDate today) {
        int due = 0;
        int onTime = 0;
        int veryLate = 0;
        for (Contribution c : contributions) {
            LocalDate echeance = c.getCycle().getDateEcheance();
            boolean paid = c.getStatut() == PaymentStatus.PAYE;
            if (!paid && echeance.isAfter(today)) {
                continue; // pas encore échue
            }
            due++;
            if (paid) {
                LocalDate paidOn = c.getDatePaiement().toLocalDate();
                if (!paidOn.isAfter(echeance)) {
                    onTime++;
                } else if (paidOn.isAfter(echeance.plusDays(3))) {
                    veryLate++;
                }
            } else if (today.isAfter(echeance.plusDays(3))) {
                veryLate++;
            }
        }
        if (due == 0) {
            return 100.0;
        }
        double score = 100.0 * onTime / due - 5.0 * veryLate;
        score = Math.max(0.0, Math.min(100.0, score));
        return Math.round(score * 10.0) / 10.0;
    }
}
