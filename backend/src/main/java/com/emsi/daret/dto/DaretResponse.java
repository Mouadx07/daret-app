package com.emsi.daret.dto;

import com.emsi.daret.enums.DaretStatus;
import com.emsi.daret.enums.Periodicite;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

public record DaretResponse(Long id, String nom, BigDecimal montant, Periodicite periodicite, LocalDate dateDebut,
                            int nombreMembres, long membresInscrits, String codeInvitation, DaretStatus statut,
                            Long organisateurId, String organisateurNom, Long graineTirage, LocalDateTime dateTirage) {
}
