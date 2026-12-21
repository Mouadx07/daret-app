package com.emsi.daret.service;

import com.emsi.daret.dto.*;
import com.emsi.daret.entity.*;
import com.emsi.daret.enums.*;
import com.emsi.daret.exception.ApiException;
import com.emsi.daret.repository.*;
import com.emsi.daret.util.Pagination;
import jakarta.persistence.criteria.Predicate;
import jakarta.persistence.criteria.Root;
import jakarta.persistence.criteria.Subquery;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.security.SecureRandom;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class DaretService {
    private static final SecureRandom RANDOM = new SecureRandom();
    private static final String CODE_CHARS = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

    private final DaretRepository daretRepository;
    private final MembershipRepository membershipRepository;
    private final CycleRepository cycleRepository;
    private final ContributionRepository contributionRepository;
    private final UserLookup userLookup;
    private final NotificationService notificationService;

    // ---------------------------------------------------------------- CRUD

    @Transactional
    public DaretResponse create(String email, CreateDaretRequest req) {
        User user = userLookup.byEmail(email);
        Daret d = daretRepository.save(Daret.builder()
                .nom(req.nom().trim())
                .montant(req.montant())
                .periodicite(req.periodicite())
                .dateDebut(req.dateDebut())
                .nombreMembres(req.nombreMembres())
                .codeInvitation(generateCode())
                .statut(DaretStatus.OUVERTE)
                .organisateur(user)
                .build());
        membershipRepository.save(Membership.builder()
                .user(user).daret(d).dateAdhesion(LocalDate.now()).statut(MemberStatus.ACTIF).build());
        return toResponse(d, user);
    }

    @Transactional(readOnly = true)
    public PageResponse<DaretResponse> list(String email, String q, DaretStatus statut, Periodicite periodicite,
                                            int page, int size) {
        User user = userLookup.byEmail(email);
        Long userId = user.getId();
        Specification<Daret> spec = (root, query, cb) -> {
            List<Predicate> p = new ArrayList<>();
            Subquery<Long> sq = query.subquery(Long.class);
            Root<Membership> m = sq.from(Membership.class);
            sq.select(m.<Long>get("id")).where(
                    cb.equal(m.get("daret"), root),
                    cb.equal(m.get("user").get("id"), userId),
                    cb.notEqual(m.get("statut"), MemberStatus.QUITTE));
            p.add(cb.or(cb.equal(root.get("organisateur").get("id"), userId), cb.exists(sq)));
            if (statut != null) {
                p.add(cb.equal(root.get("statut"), statut));
            }
            if (periodicite != null) {
                p.add(cb.equal(root.get("periodicite"), periodicite));
            }
            if (q != null && !q.isBlank()) {
                p.add(cb.like(cb.lower(root.<String>get("nom")), "%" + q.trim().toLowerCase() + "%"));
            }
            return cb.and(p.toArray(new Predicate[0]));
        };
        Page<Daret> result = daretRepository.findAll(spec, Pagination.of(page, size, Sort.by("id").descending()));
        return PageResponse.from(result.map(d -> toResponse(d, user)));
    }

    @Transactional(readOnly = true)
    public PageResponse<DaretResponse> listAll(Pageable pageable) {
        return PageResponse.from(daretRepository.findAll(pageable).map(d -> toResponse(d, null)));
    }

    @Transactional(readOnly = true)
    public DaretResponse get(String email, Long id) {
        User user = userLookup.byEmail(email);
        Daret d = find(id);
        requireAccess(user, d);
        return toResponse(d, user);
    }

    @Transactional
    public DaretResponse update(String email, Long id, CreateDaretRequest req) {
        User user = userLookup.byEmail(email);
        Daret d = find(id);
        requireOrganizer(user, d);
        requireOpen(d);
        long inscrits = membershipRepository.countByDaret_IdAndStatutIn(id, List.of(MemberStatus.ACTIF, MemberStatus.EN_ATTENTE));
        if (req.nombreMembres() < inscrits) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "TOO_FEW_SLOTS",
                    "Le nombre de membres ne peut pas être inférieur au nombre d'inscrits (" + inscrits + ")");
        }
        d.setNom(req.nom().trim());
        d.setMontant(req.montant());
        d.setPeriodicite(req.periodicite());
        d.setNombreMembres(req.nombreMembres());
        d.setDateDebut(req.dateDebut());
        return toResponse(daretRepository.save(d), user);
    }

    @Transactional
    public void cancel(String email, Long id) {
        User user = userLookup.byEmail(email);
        Daret d = find(id);
        requireOrganizer(user, d);
        requireOpen(d);
        d.setStatut(DaretStatus.ANNULEE);
        daretRepository.save(d);
    }

    // ---------------------------------------------------------------- membres

    @Transactional
    public MemberResponse join(String email, String code) {
        User user = userLookup.byEmail(email);
        Daret d = daretRepository.findByCodeInvitation(code.trim().toUpperCase())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "INVALID_CODE", "Code d'invitation invalide"));
        requireOpen(d);
        Optional<Membership> existing = membershipRepository.findByUser_IdAndDaret_Id(user.getId(), d.getId());
        if (existing.isPresent() && existing.get().getStatut() != MemberStatus.QUITTE) {
            throw new ApiException(HttpStatus.CONFLICT, "ALREADY_MEMBER", "Vous êtes déjà inscrit à cette daret");
        }
        long occupied = membershipRepository.countByDaret_IdAndStatutIn(d.getId(), List.of(MemberStatus.ACTIF, MemberStatus.EN_ATTENTE));
        if (occupied >= d.getNombreMembres()) {
            throw new ApiException(HttpStatus.CONFLICT, "DARET_FULL", "Cette daret est complète");
        }
        Membership m = existing.orElseGet(() -> Membership.builder().user(user).daret(d).build());
        m.setStatut(MemberStatus.EN_ATTENTE);
        m.setDateAdhesion(LocalDate.now());
        m.setOrdrePassage(null);
        m = membershipRepository.save(m);
        notificationService.send(d.getOrganisateur(), NotificationType.INVITATION,
                user.getNom() + " souhaite rejoindre « " + d.getNom() + " ».", d);
        return toMember(m);
    }

    @Transactional(readOnly = true)
    public List<MemberResponse> members(String email, Long daretId) {
        User user = userLookup.byEmail(email);
        Daret d = find(daretId);
        requireAccess(user, d);
        return membershipRepository.findByDaret_Id(daretId).stream()
                .filter(m -> m.getStatut() != MemberStatus.QUITTE)
                .map(this::toMember)
                .sorted(Comparator.comparing(MemberResponse::ordrePassage, Comparator.nullsLast(Comparator.<Integer>naturalOrder()))
                        .thenComparing(MemberResponse::membershipId))
                .toList();
    }

    @Transactional
    public MemberResponse updateMemberStatus(String email, Long daretId, Long memberId, MemberStatus statut) {
        User user = userLookup.byEmail(email);
        Daret d = find(daretId);
        requireOrganizer(user, d);
        if (statut != MemberStatus.ACTIF && statut != MemberStatus.SUSPENDU) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "INVALID_STATUS", "Statuts autorisés : ACTIF ou SUSPENDU");
        }
        Membership m = getMembership(daretId, memberId);
        if (statut == MemberStatus.SUSPENDU && m.getUser().getId().equals(d.getOrganisateur().getId())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "CANNOT_SUSPEND_ORGANIZER", "L'organisateur ne peut pas être suspendu");
        }
        if (statut == MemberStatus.ACTIF && m.getStatut() == MemberStatus.EN_ATTENTE) {
            requireOpen(d);
        }
        m.setStatut(statut);
        m = membershipRepository.save(m);
        if (statut == MemberStatus.ACTIF) {
            notificationService.send(m.getUser(), NotificationType.INVITATION,
                    "Votre adhésion à « " + d.getNom() + " » a été acceptée.", d);
        }
        return toMember(m);
    }

    @Transactional
    public void removeMember(String email, Long daretId, Long memberId) {
        User user = userLookup.byEmail(email);
        Daret d = find(daretId);
        requireOrganizer(user, d);
        requireOpen(d);
        Membership m = getMembership(daretId, memberId);
        if (m.getUser().getId().equals(d.getOrganisateur().getId())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "CANNOT_REMOVE_ORGANIZER", "L'organisateur ne peut pas être retiré");
        }
        boolean demande = m.getStatut() == MemberStatus.EN_ATTENTE;
        m.setStatut(MemberStatus.QUITTE);
        m.setOrdrePassage(null);
        membershipRepository.save(m);
        notificationService.send(m.getUser(), NotificationType.INVITATION, demande
                ? "Votre demande pour « " + d.getNom() + " » n'a pas été acceptée."
                : "Vous avez été retiré(e) de « " + d.getNom() + " ».");
    }

    @Transactional
    public void leave(String email, Long daretId) {
        User user = userLookup.byEmail(email);
        Daret d = find(daretId);
        requireOpen(d);
        if (d.getOrganisateur().getId().equals(user.getId())) {
            throw new ApiException(HttpStatus.CONFLICT, "ORGANIZER_CANNOT_LEAVE", "L'organisateur doit annuler la daret plutôt que la quitter");
        }
        Membership m = membershipRepository.findByUser_IdAndDaret_Id(user.getId(), daretId)
                .filter(x -> x.getStatut() != MemberStatus.QUITTE)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "NOT_MEMBER", "Vous n'êtes pas inscrit à cette daret"));
        boolean demande = m.getStatut() == MemberStatus.EN_ATTENTE;
        m.setStatut(MemberStatus.QUITTE);
        m.setOrdrePassage(null);
        membershipRepository.save(m);
        notificationService.send(d.getOrganisateur(), NotificationType.INVITATION, demande
                ? user.getNom() + " a annulé sa demande pour « " + d.getNom() + " »."
                : user.getNom() + " a quitté « " + d.getNom() + " ».", d);
    }

    // ---------------------------------------------------------------- ordre et cycles

    @Transactional
    public DrawResponse draw(String email, Long id) {
        User user = userLookup.byEmail(email);
        Daret d = find(id);
        requireOrganizer(user, d);
        requireOpen(d);
        List<Membership> actives = new ArrayList<>(membershipRepository.findByDaret_IdAndStatut(id, MemberStatus.ACTIF));
        requireComplete(d, actives);
        actives.sort(Comparator.comparing(Membership::getId));
        long seed = RANDOM.nextLong();
        Collections.shuffle(actives, new Random(seed));
        return startDaret(d, actives, seed);
    }

    @Transactional
    public DrawResponse setOrder(String email, Long id, List<Long> membershipIds) {
        User user = userLookup.byEmail(email);
        Daret d = find(id);
        requireOrganizer(user, d);
        requireOpen(d);
        List<Membership> actives = membershipRepository.findByDaret_IdAndStatut(id, MemberStatus.ACTIF);
        requireComplete(d, actives);
        Map<Long, Membership> byId = actives.stream().collect(Collectors.toMap(Membership::getId, m -> m));
        if (membershipIds.size() != actives.size()
                || new HashSet<>(membershipIds).size() != actives.size()
                || !byId.keySet().containsAll(membershipIds)) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "INVALID_ORDER",
                    "L'ordre doit contenir exactement une fois chaque membre actif");
        }
        List<Membership> ordered = membershipIds.stream().map(byId::get).toList();
        return startDaret(d, ordered, null);
    }

    @Transactional(readOnly = true)
    public List<CycleResponse> cycles(String email, Long id) {
        User user = userLookup.byEmail(email);
        Daret d = find(id);
        requireAccess(user, d);
        return cycleRepository.findByDaret_IdOrderByNumeroAsc(id).stream().map(c -> {
            List<Contribution> contribs = contributionRepository.findByCycle_Id(c.getId());
            long paid = contribs.stream().filter(x -> x.getStatut() == PaymentStatus.PAYE).count();
            List<CycleResponse.PendingPayer> pending = contribs.stream()
                    .filter(x -> x.getStatut() != PaymentStatus.PAYE && x.getMembership().getStatut() == MemberStatus.ACTIF)
                    .sorted(Comparator.comparing((Contribution x) -> x.getMembership().getOrdrePassage(),
                            Comparator.nullsLast(Comparator.naturalOrder())))
                    .map(x -> new CycleResponse.PendingPayer(x.getMembership().getUser().getId(),
                            x.getMembership().getUser().getNom(), x.getStatut()))
                    .toList();
            return new CycleResponse(c.getId(), c.getNumero(), c.getDateEcheance(), c.getCagnotte(), c.getStatut(),
                    c.getBeneficiaire().getId(), c.getBeneficiaire().getUser().getNom(), paid, contribs.size(), pending);
        }).toList();
    }

    private DrawResponse startDaret(Daret d, List<Membership> ordered, Long seed) {
        if (d.getDateDebut().isBefore(LocalDate.now())) {
            throw new ApiException(HttpStatus.CONFLICT, "START_DATE_PASSED",
                    "La date de début est dépassée : modifiez la daret avant de fixer l'ordre");
        }
        int rank = 1;
        for (Membership m : ordered) {
            m.setOrdrePassage(rank++);
        }
        membershipRepository.saveAll(ordered);

        BigDecimal cagnotte = d.getMontant().multiply(BigDecimal.valueOf(ordered.size()));
        List<Cycle> cycles = new ArrayList<>();
        for (int k = 0; k < ordered.size(); k++) {
            cycles.add(Cycle.builder()
                    .daret(d)
                    .numero(k + 1)
                    .dateEcheance(echeance(d.getDateDebut(), d.getPeriodicite(), k))
                    .cagnotte(cagnotte)
                    .beneficiaire(ordered.get(k))
                    .statut(k == 0 ? CycleStatus.EN_COURS : CycleStatus.A_VENIR)
                    .build());
        }
        cycleRepository.saveAll(cycles);

        List<Contribution> contributions = new ArrayList<>();
        for (Cycle c : cycles) {
            for (Membership m : ordered) {
                contributions.add(Contribution.builder()
                        .cycle(c).membership(m).montant(d.getMontant()).statut(PaymentStatus.EN_ATTENTE).build());
            }
        }
        contributionRepository.saveAll(contributions);

        d.setStatut(DaretStatus.EN_COURS);
        d.setGraineTirage(seed);
        d.setDateTirage(LocalDateTime.now());
        daretRepository.save(d);

        for (Membership m : ordered) {
            notificationService.send(m.getUser(), NotificationType.ORDRE_FIXE,
                    "L'ordre de passage de « " + d.getNom() + " » est fixé : vous êtes en position " + m.getOrdrePassage() + ".", d);
        }
        return new DrawResponse(seed, d.getDateTirage(), ordered.stream().map(this::toMember).toList());
    }

    /** Échéance du tour k (k commence à 0) selon la périodicité. */
    static LocalDate echeance(LocalDate debut, Periodicite periodicite, int k) {
        return switch (periodicite) {
            case HEBDOMADAIRE -> debut.plusWeeks(k);
            case QUINZAINE -> debut.plusWeeks(2L * k);
            case MENSUELLE -> debut.plusMonths(k);
        };
    }

    // ---------------------------------------------------------------- utilitaires

    private Daret find(Long id) {
        return daretRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "DARET_NOT_FOUND", "Daret introuvable"));
    }

    private Membership getMembership(Long daretId, Long memberId) {
        return membershipRepository.findById(memberId)
                .filter(x -> x.getDaret().getId().equals(daretId))
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "MEMBER_NOT_FOUND", "Membre introuvable dans cette daret"));
    }

    private void requireAccess(User user, Daret d) {
        if (user.getRole() == Role.ADMIN || d.getOrganisateur().getId().equals(user.getId())) {
            return;
        }
        boolean member = membershipRepository.findByUser_IdAndDaret_Id(user.getId(), d.getId())
                .filter(m -> m.getStatut() != MemberStatus.QUITTE).isPresent();
        if (!member) {
            throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "Accès refusé à cette daret");
        }
    }

    private void requireOrganizer(User user, Daret d) {
        if (!d.getOrganisateur().getId().equals(user.getId())) {
            throw new ApiException(HttpStatus.FORBIDDEN, "NOT_ORGANIZER", "Seul l'organisateur peut effectuer cette action");
        }
    }

    private void requireOpen(Daret d) {
        if (d.getStatut() != DaretStatus.OUVERTE) {
            throw new ApiException(HttpStatus.CONFLICT, "DARET_NOT_OPEN", "La daret a déjà démarré, est terminée ou annulée");
        }
    }

    private void requireComplete(Daret d, List<Membership> actives) {
        if (actives.size() != d.getNombreMembres()) {
            throw new ApiException(HttpStatus.CONFLICT, "DARET_INCOMPLETE",
                    "La daret doit être complète : " + actives.size() + "/" + d.getNombreMembres() + " membres actifs");
        }
    }

    private String generateCode() {
        String code;
        do {
            StringBuilder sb = new StringBuilder(8);
            for (int i = 0; i < 8; i++) {
                sb.append(CODE_CHARS.charAt(RANDOM.nextInt(CODE_CHARS.length())));
            }
            code = sb.toString();
        } while (daretRepository.existsByCodeInvitation(code));
        return code;
    }

    /** viewer : utilisateur qui consulte, pour sa position et son statut (null pour la vue administrateur). */
    DaretResponse toResponse(Daret d, User viewer) {
        long inscrits = membershipRepository.countByDaret_IdAndStatutIn(d.getId(), List.of(MemberStatus.ACTIF, MemberStatus.EN_ATTENTE));
        Integer tourActuel = d.getStatut() == DaretStatus.EN_COURS
                ? cycleRepository.findFirstByDaret_IdAndStatut(d.getId(), CycleStatus.EN_COURS).map(Cycle::getNumero).orElse(null)
                : null;
        Optional<Membership> mine = viewer == null ? Optional.empty()
                : membershipRepository.findByUser_IdAndDaret_Id(viewer.getId(), d.getId())
                        .filter(m -> m.getStatut() != MemberStatus.QUITTE);
        return new DaretResponse(d.getId(), d.getNom(), d.getMontant(), d.getPeriodicite(), d.getDateDebut(),
                d.getNombreMembres(), inscrits, d.getCodeInvitation(), d.getStatut(),
                d.getOrganisateur().getId(), d.getOrganisateur().getNom(), d.getGraineTirage(), d.getDateTirage(),
                tourActuel, mine.map(Membership::getOrdrePassage).orElse(null),
                mine.map(Membership::getStatut).orElse(null));
    }

    private MemberResponse toMember(Membership m) {
        return new MemberResponse(m.getId(), m.getUser().getId(), m.getUser().getNom(), m.getOrdrePassage(),
                m.getStatut(), m.getUser().getScoreFiabilite());
    }
}
