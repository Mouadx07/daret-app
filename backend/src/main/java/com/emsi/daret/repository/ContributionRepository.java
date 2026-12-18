package com.emsi.daret.repository;

import com.emsi.daret.entity.Contribution;
import com.emsi.daret.enums.CycleStatus;
import com.emsi.daret.enums.PaymentStatus;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.Collection;
import java.util.List;
import java.util.Optional;

public interface ContributionRepository extends JpaRepository<Contribution, Long> {
    Optional<Contribution> findByCycle_IdAndMembership_Id(Long cycleId, Long membershipId);

    List<Contribution> findByCycle_Id(Long cycleId);

    Optional<Contribution> findByCodeRecu(String codeRecu);

    Page<Contribution> findByMembership_User_Id(Long userId, Pageable pageable);

    Page<Contribution> findByMembership_User_IdAndStatut(Long userId, PaymentStatus statut, Pageable pageable);

    List<Contribution> findByMembership_User_Id(Long userId);

    List<Contribution> findByMembership_User_IdAndStatutInAndCycle_Statut(
            Long userId, Collection<PaymentStatus> statuts, CycleStatus cycleStatut);

    /** Null s'il n'y a aucune cotisation payée. */
    @Query("select sum(c.montant) from Contribution c where c.membership.user.id = :userId and c.statut = com.emsi.daret.enums.PaymentStatus.PAYE")
    BigDecimal sumPaidByUser(@Param("userId") Long userId);

    @Query("select sum(c.montant) from Contribution c where c.statut = com.emsi.daret.enums.PaymentStatus.PAYE")
    BigDecimal sumPaid();

    @Query("select c from Contribution c join fetch c.membership m join fetch m.user join fetch c.cycle cy join fetch cy.daret "
            + "where c.statut in :statuts and cy.statut = :cycleStatut and cy.dateEcheance < :date")
    List<Contribution> findOverdue(@Param("statuts") Collection<PaymentStatus> statuts,
                                   @Param("cycleStatut") CycleStatus cycleStatut,
                                   @Param("date") LocalDate date);

    @Query("select c from Contribution c join fetch c.membership m join fetch m.user join fetch c.cycle cy join fetch cy.daret "
            + "where c.statut = :statut and cy.statut = :cycleStatut and cy.dateEcheance = :date")
    List<Contribution> findDueOn(@Param("statut") PaymentStatus statut,
                                 @Param("cycleStatut") CycleStatus cycleStatut,
                                 @Param("date") LocalDate date);
}
