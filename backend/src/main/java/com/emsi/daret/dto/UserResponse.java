package com.emsi.daret.dto;

import com.emsi.daret.entity.User;
import com.emsi.daret.enums.Role;

public record UserResponse(Long id, String nom, String email, String telephone, Role role, double scoreFiabilite) {
    public static UserResponse from(User u) {
        return new UserResponse(u.getId(), u.getNom(), u.getEmail(), u.getTelephone(), u.getRole(), u.getScoreFiabilite());
    }
}
