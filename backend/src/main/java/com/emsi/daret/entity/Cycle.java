package com.emsi.daret.entity;

import com.emsi.daret.enums.CycleStatus;
import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDate;

@Entity
@Table(name = "cycles")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class Cycle {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "daret_id")
    private Daret daret;

    @Column(nullable = false)
    private int numero;

    @Column(nullable = false)
    private LocalDate dateEcheance;

    @Column(nullable = false, precision = 12, scale = 2)
    private BigDecimal cagnotte;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "beneficiaire_id")
    private Membership beneficiaire;

    @Enumerated(EnumType.STRING) @Column(nullable = false)
    private CycleStatus statut;
}
