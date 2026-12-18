package com.emsi.daret.entity;

import com.emsi.daret.enums.NotificationType;
import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "notifications")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class Notification {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id")
    private User user;

    /** Daret concernée (null pour une notification générale). */
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "daret_id")
    private Daret daret;

    @Column(nullable = false, length = 500)
    private String message;

    @Enumerated(EnumType.STRING) @Column(nullable = false)
    private NotificationType type;

    @Column(nullable = false) @Builder.Default
    private boolean lue = false;

    @Column(nullable = false) @Builder.Default
    private LocalDateTime dateEnvoi = LocalDateTime.now();
}
