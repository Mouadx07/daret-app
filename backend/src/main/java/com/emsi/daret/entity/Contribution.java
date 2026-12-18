package com.emsi.daret.entity;

import com.emsi.daret.enums.PaymentStatus;
import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "contributions",
       uniqueConstraints = @UniqueConstraint(columnNames = {"cycle_id", "membership_id"}))
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class Contribution {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "cycle_id")
    private Cycle cycle;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "membership_id")
    private Membership membership;

    @Column(nullable = false, precision = 12, scale = 2)
    private BigDecimal montant;

    private LocalDateTime datePaiement;

    @Column(unique = true)
    private String codeRecu;

    @Enumerated(EnumType.STRING) @Column(nullable = false)
    private PaymentStatus statut;
}
