package com.emsi.daret.dto;

import com.emsi.daret.enums.DaretStatus;
import com.emsi.daret.enums.MemberStatus;
import com.emsi.daret.enums.Periodicite;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * tourActuel : numéro du tour en cours (null si aucun).
 * maPosition : ordre de passage de l'utilisateur qui consulte (null s'il n'en a pas).
 * monStatut : statut d'adhésion de l'utilisateur qui consulte (null s'il n'est pas inscrit).
 */
public record DaretResponse(Long id, String nom, BigDecimal montant, Periodicite periodicite, LocalDate dateDebut,
                            int nombreMembres, long membresInscrits, String codeInvitation, DaretStatus statut,
                            Long organisateurId, String organisateurNom, Long graineTirage, LocalDateTime dateTirage,
                            Integer tourActuel, Integer maPosition,
                            MemberStatus monStatut) {
}
