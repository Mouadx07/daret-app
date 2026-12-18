package com.emsi.daret.service;

import com.emsi.daret.dto.PageResponse;
import com.emsi.daret.dto.SignalementRequest;
import com.emsi.daret.dto.SignalementResponse;
import com.emsi.daret.entity.Daret;
import com.emsi.daret.entity.Signalement;
import com.emsi.daret.entity.User;
import com.emsi.daret.exception.ApiException;
import com.emsi.daret.repository.DaretRepository;
import com.emsi.daret.repository.SignalementRepository;
import com.emsi.daret.util.Pagination;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class SignalementService {
    private final SignalementRepository signalementRepository;
    private final DaretRepository daretRepository;
    private final UserLookup userLookup;

    @Transactional
    public SignalementResponse create(String email, SignalementRequest req) {
        User auteur = userLookup.byEmail(email);
        Daret daret = daretRepository.findById(req.daretId())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "DARET_NOT_FOUND", "Daret introuvable"));
        Signalement s = Signalement.builder()
                .daret(daret)
                .auteur(auteur)
                .motif(req.motif().trim())
                .build();
        return SignalementResponse.from(signalementRepository.save(s));
    }

    @Transactional(readOnly = true)
    public PageResponse<SignalementResponse> list(int page, int size) {
        return PageResponse.from(signalementRepository
                .findAllByOrderByResoluAscDateCreationDesc(Pagination.of(page, size, Sort.unsorted()))
                .map(SignalementResponse::from));
    }

    @Transactional
    public SignalementResponse resolve(Long id) {
        Signalement s = signalementRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "REPORT_NOT_FOUND", "Signalement introuvable"));
        s.setResolu(true);
        return SignalementResponse.from(signalementRepository.save(s));
    }
}
