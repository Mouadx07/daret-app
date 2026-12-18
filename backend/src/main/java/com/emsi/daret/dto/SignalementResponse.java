package com.emsi.daret.dto;

import com.emsi.daret.entity.Signalement;

import java.time.LocalDateTime;

public record SignalementResponse(
        Long id,
        Long daretId,
        String daretNom,
        String auteurNom,
        String motif,
        boolean resolu,
        LocalDateTime dateCreation) {
    public static SignalementResponse from(Signalement s) {
        return new SignalementResponse(
                s.getId(),
                s.getDaret().getId(),
                s.getDaret().getNom(),
                s.getAuteur().getNom(),
                s.getMotif(),
                s.isResolu(),
                s.getDateCreation());
    }
}
