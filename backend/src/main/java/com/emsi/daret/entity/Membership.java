package com.emsi.daret.entity;

import com.emsi.daret.enums.MemberStatus;
import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDate;

@Entity
@Table(name = "memberships",
       uniqueConstraints = @UniqueConstraint(columnNames = {"user_id", "daret_id"}))
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class Membership {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id")
    private User user;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "daret_id")
    private Daret daret;

    private Integer ordrePassage;

    @Column(nullable = false)
    private LocalDate dateAdhesion;

    @Enumerated(EnumType.STRING) @Column(nullable = false)
    private MemberStatus statut;
}
