package com.emsi.daret.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "signalements")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class Signalement {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "daret_id")
    private Daret daret;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "auteur_id")
    private User auteur;

    @Column(nullable = false, length = 500)
    private String motif;

    @Column(nullable = false) @Builder.Default
    private boolean resolu = false;

    @Column(nullable = false) @Builder.Default
    private LocalDateTime dateCreation = LocalDateTime.now();
}
