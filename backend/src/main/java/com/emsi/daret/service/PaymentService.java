package com.emsi.daret.service;

import com.emsi.daret.dto.ContributionResponse;
import com.emsi.daret.dto.PageResponse;
import com.emsi.daret.dto.ReceiptResponse;
import com.emsi.daret.entity.*;
import com.emsi.daret.enums.*;
import com.emsi.daret.exception.ApiException;
import com.emsi.daret.repository.*;
import com.emsi.daret.util.Pagination;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class PaymentService {
    private final ContributionRepository contributionRepository;
    private final CycleRepository cycleRepository;
    private final MembershipRepository membershipRepository;
    private final DaretRepository daretRepository;
    private final UserLookup userLookup;
    private final NotificationService notificationService;
    private final ScoreService scoreService;

    /** Paiement simulé : aucune transaction réelle, la cotisation est simplement validée. */
    @Transactional
    public ContributionResponse pay(String email, Long cycleId) {
        User user = userLookup.byEmail(email);
        Cycle cycle = findCycle(cycleId);
        Daret d = cycle.getDaret();
        if (d.getStatut() != DaretStatus.EN_COURS) {
            throw new ApiException(HttpStatus.CONFLICT, "DARET_NOT_ACTIVE", "Cette daret n'est pas en cours");
        }
        Membership m = membershipRepository.findByUser_IdAndDaret_Id(user.getId(), d.getId())
                .filter(x -> x.getStatut() == MemberStatus.ACTIF)
                .orElseThrow(() -> new ApiException(HttpStatus.FORBIDDEN, "NOT_MEMBER", "Vous n'êtes pas membre actif de cette daret"));
        if (cycle.getStatut() != CycleStatus.EN_COURS) {
            throw new ApiException(HttpStatus.CONFLICT, "CYCLE_NOT_OPEN", "Ce tour n'est pas en cours de collecte");
        }
        Contribution c = contributionRepository.findByCycle_IdAndMembership_Id(cycleId, m.getId())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "CONTRIBUTION_NOT_FOUND", "Cotisation introuvable"));
        if (c.getStatut() == PaymentStatus.PAYE) {
            throw new ApiException(HttpStatus.CONFLICT, "ALREADY_PAID", "Cotisation déjà payée");
        }
        c.setStatut(PaymentStatus.PAYE);
        c.setDatePaiement(LocalDateTime.now());
        c.setCodeRecu("REC-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12).toUpperCase());
        c = contributionRepository.save(c);

        User beneficiary = cycle.getBeneficiaire().getUser();
        if (!beneficiary.getId().equals(user.getId())) {
            notificationService.send(beneficiary, NotificationType.PAIEMENT_RECU,
                    user.getNom() + " a payé sa cotisation du tour " + cycle.getNumero() + " de « " + d.getNom() + " ».", d);
        }
        scoreService.recompute(user);
        if (allPaid(cycleId)) {
            closeCycle(cycle);
        }
        return toResponse(c);
    }

    /** Clôture manuelle par l'organisateur. Sans force, toutes les cotisations doivent être reçues. */
    @Transactional
    public void close(String email, Long cycleId, boolean force) {
        User user = userLookup.byEmail(email);
        Cycle cycle = findCycle(cycleId);
        if (!cycle.getDaret().getOrganisateur().getId().equals(user.getId())) {
            throw new ApiException(HttpStatus.FORBIDDEN, "NOT_ORGANIZER", "Seul l'organisateur peut clôturer un tour");
        }
        if (cycle.getStatut() != CycleStatus.EN_COURS) {
            throw new ApiException(HttpStatus.CONFLICT, "CYCLE_NOT_OPEN", "Ce tour n'est pas en cours");
        }
        if (!force && !allPaid(cycleId)) {
            throw new ApiException(HttpStatus.CONFLICT, "CONTRIBUTIONS_MISSING",
                    "Des cotisations manquent encore pour ce tour");
        }
        closeCycle(cycle);
    }

    @Transactional(readOnly = true)
    public PageResponse<ContributionResponse> mine(String email, PaymentStatus statut, int page, int size) {
        User user = userLookup.byEmail(email);
        var pageable = Pagination.of(page, size, Sort.by("id").descending());
        Page<Contribution> result = statut == null
                ? contributionRepository.findByMembership_User_Id(user.getId(), pageable)
                : contributionRepository.findByMembership_User_IdAndStatut(user.getId(), statut, pageable);
        return PageResponse.from(result.map(this::toResponse));
    }

    @Transactional(readOnly = true)
    public ReceiptResponse receipt(String email, Long contributionId) {
        User user = userLookup.byEmail(email);
        Contribution c = contributionRepository.findById(contributionId)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "CONTRIBUTION_NOT_FOUND", "Cotisation introuvable"));
        boolean owner = c.getMembership().getUser().getId().equals(user.getId());
        boolean organizer = c.getCycle().getDaret().getOrganisateur().getId().equals(user.getId());
        if (!owner && !organizer && user.getRole() != Role.ADMIN) {
            throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "Accès refusé à ce reçu");
        }
        if (c.getStatut() != PaymentStatus.PAYE) {
            throw new ApiException(HttpStatus.CONFLICT, "NOT_PAID", "Cette cotisation n'est pas encore payée");
        }
        return toReceipt(c);
    }

    @Transactional(readOnly = true)
    public ReceiptResponse verify(String code) {
        Contribution c = contributionRepository.findByCodeRecu(code.trim().toUpperCase())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "RECEIPT_NOT_FOUND", "Reçu introuvable ou invalide"));
        return toReceipt(c);
    }

    // ---------------------------------------------------------------- interne

    private void closeCycle(Cycle cycle) {
        cycle.setStatut(CycleStatus.CLOTURE);
        cycleRepository.save(cycle);
        Daret d = cycle.getDaret();
        Optional<Cycle> next = cycleRepository.findByDaret_IdAndNumero(d.getId(), cycle.getNumero() + 1);
        if (next.isPresent()) {
            Cycle n = next.get();
            n.setStatut(CycleStatus.EN_COURS);
            cycleRepository.save(n);
            notificationService.send(n.getBeneficiaire().getUser(), NotificationType.VOTRE_TOUR,
                    "C'est bientôt votre tour dans « " + d.getNom() + " » : la cagnotte de " + n.getCagnotte()
                            + " MAD vous sera versée au tour " + n.getNumero() + ".", d);
        } else {
            d.setStatut(DaretStatus.TERMINEE);
            daretRepository.save(d);
        }
    }

    private boolean allPaid(Long cycleId) {
        List<Contribution> all = contributionRepository.findByCycle_Id(cycleId);
        return all.stream().allMatch(x -> x.getStatut() == PaymentStatus.PAYE
                || x.getMembership().getStatut() != MemberStatus.ACTIF);
    }

    private Cycle findCycle(Long id) {
        return cycleRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "CYCLE_NOT_FOUND", "Tour introuvable"));
    }

    private ContributionResponse toResponse(Contribution c) {
        Cycle cy = c.getCycle();
        return new ContributionResponse(c.getId(), cy.getId(), cy.getNumero(), cy.getDaret().getId(), cy.getDaret().getNom(),
                cy.getDateEcheance(), c.getMontant(), c.getDatePaiement(), c.getCodeRecu(), c.getStatut());
    }

    private ReceiptResponse toReceipt(Contribution c) {
        return new ReceiptResponse(c.getCodeRecu(), true, c.getCycle().getDaret().getNom(), c.getCycle().getNumero(),
                c.getMembership().getUser().getNom(), c.getMontant(), c.getDatePaiement());
    }
}
