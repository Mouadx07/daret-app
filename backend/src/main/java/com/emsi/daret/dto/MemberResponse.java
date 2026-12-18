package com.emsi.daret.dto;

import com.emsi.daret.enums.MemberStatus;

public record MemberResponse(Long membershipId, Long userId, String nom, Integer ordrePassage, MemberStatus statut,
                             double scoreFiabilite) {
}
