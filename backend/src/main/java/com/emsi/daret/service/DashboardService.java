package com.emsi.daret.service;

import com.emsi.daret.dto.DashboardResponse;
import com.emsi.daret.dto.NextDue;
import com.emsi.daret.entity.Contribution;
import com.emsi.daret.entity.User;
import com.emsi.daret.enums.CycleStatus;
import com.emsi.daret.enums.DaretStatus;
import com.emsi.daret.enums.MemberStatus;
import com.emsi.daret.enums.PaymentStatus;
import com.emsi.daret.repository.ContributionRepository;
import com.emsi.daret.repository.MembershipRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.Comparator;
import java.util.List;

@Service
@RequiredArgsConstructor
public class DashboardService {
    private final MembershipRepository membershipRepository;
    private final ContributionRepository contributionRepository;
    private final UserLookup userLookup;

    @Transactional(readOnly = true)
    public DashboardResponse get(String email) {
        User user = userLookup.byEmail(email);
        long actives = membershipRepository.findByUser_IdAndStatut(user.getId(), MemberStatus.ACTIF).stream()
                .filter(m -> m.getDaret().getStatut() == DaretStatus.EN_COURS).count();
        BigDecimal total = contributionRepository.sumPaidByUser(user.getId());
        List<Contribution> pending = contributionRepository.findByMembership_User_IdAndStatutInAndCycle_Statut(
                user.getId(), List.of(PaymentStatus.EN_ATTENTE, PaymentStatus.EN_RETARD), CycleStatus.EN_COURS);
        NextDue next = pending.stream()
                .min(Comparator.comparing((Contribution c) -> c.getCycle().getDateEcheance()))
                .map(c -> new NextDue(c.getCycle().getDaret().getId(), c.getCycle().getDaret().getNom(),
                        c.getCycle().getId(), c.getCycle().getDateEcheance(), c.getMontant(), c.getStatut()))
                .orElse(null);
        return new DashboardResponse(user.getScoreFiabilite(), actives,
                total == null ? BigDecimal.ZERO : total, pending.size(), next);
    }
}
