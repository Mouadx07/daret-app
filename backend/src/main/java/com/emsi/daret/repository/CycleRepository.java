package com.emsi.daret.repository;

import com.emsi.daret.entity.Cycle;
import com.emsi.daret.enums.CycleStatus;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface CycleRepository extends JpaRepository<Cycle, Long> {
    List<Cycle> findByDaret_IdOrderByNumeroAsc(Long daretId);

    Optional<Cycle> findByDaret_IdAndNumero(Long daretId, int numero);

    Optional<Cycle> findFirstByDaret_IdAndStatut(Long daretId, CycleStatus statut);
}
