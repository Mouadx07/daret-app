package com.emsi.daret.repository;

import com.emsi.daret.entity.Daret;
import com.emsi.daret.enums.DaretStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

import java.util.Optional;

public interface DaretRepository extends JpaRepository<Daret, Long>, JpaSpecificationExecutor<Daret> {
    Optional<Daret> findByCodeInvitation(String codeInvitation);

    boolean existsByCodeInvitation(String codeInvitation);

    long countByStatut(DaretStatus statut);
}
