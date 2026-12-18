package com.emsi.daret.dto;

import com.emsi.daret.entity.User;
import com.emsi.daret.enums.Role;
import com.emsi.daret.enums.UserStatus;

public record AdminUserResponse(Long id, String nom, String email, Role role, UserStatus statut, double scoreFiabilite) {
    public static AdminUserResponse from(User u) {
        return new AdminUserResponse(u.getId(), u.getNom(), u.getEmail(), u.getRole(), u.getStatut(), u.getScoreFiabilite());
    }
}
