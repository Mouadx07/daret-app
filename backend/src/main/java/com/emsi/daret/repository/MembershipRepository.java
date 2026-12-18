package com.emsi.daret.repository;

import com.emsi.daret.entity.Membership;
import com.emsi.daret.enums.MemberStatus;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Collection;
import java.util.List;
import java.util.Optional;

public interface MembershipRepository extends JpaRepository<Membership, Long> {
    Optional<Membership> findByUser_IdAndDaret_Id(Long userId, Long daretId);

    List<Membership> findByDaret_Id(Long daretId);

    List<Membership> findByDaret_IdAndStatut(Long daretId, MemberStatus statut);

    long countByDaret_IdAndStatutIn(Long daretId, Collection<MemberStatus> statuts);

    List<Membership> findByUser_IdAndStatut(Long userId, MemberStatus statut);
}
