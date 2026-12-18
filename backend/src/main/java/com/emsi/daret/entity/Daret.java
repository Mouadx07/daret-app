package com.emsi.daret.entity;

import com.emsi.daret.enums.DaretStatus;
import com.emsi.daret.enums.Periodicite;
import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "darets")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class Daret {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String nom;

    @Column(nullable = false, precision = 12, scale = 2)
    private BigDecimal montant;

    @Enumerated(EnumType.STRING) @Column(nullable = false)
    private Periodicite periodicite;

    private LocalDate dateDebut;

    @Column(nullable = false)
    private int nombreMembres;

    @Column(nullable = false, unique = true, length = 12)
    private String codeInvitation;

    @Enumerated(EnumType.STRING) @Column(nullable = false)
    private DaretStatus statut;

    /** Graine du tirage au sort (null si l'ordre a été fixé manuellement) : permet de vérifier le tirage. */
    private Long graineTirage;

    /** Date à laquelle l'ordre de passage a été fixé. */
    private LocalDateTime dateTirage;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "organisateur_id")
    private User organisateur;
}
