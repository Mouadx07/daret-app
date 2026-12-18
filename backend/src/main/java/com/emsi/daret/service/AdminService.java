package com.emsi.daret.service;

import com.emsi.daret.dto.AdminStatsResponse;
import com.emsi.daret.dto.AdminUserResponse;
import com.emsi.daret.dto.PageResponse;
import com.emsi.daret.entity.User;
import com.emsi.daret.enums.DaretStatus;
import com.emsi.daret.enums.Role;
import com.emsi.daret.enums.UserStatus;
import com.emsi.daret.exception.ApiException;
import com.emsi.daret.repository.ContributionRepository;
import com.emsi.daret.repository.DaretRepository;
import com.emsi.daret.repository.UserRepository;
import com.emsi.daret.util.Pagination;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;

@Service
@RequiredArgsConstructor
public class AdminService {
    private final UserRepository userRepository;
    private final DaretRepository daretRepository;
    private final ContributionRepository contributionRepository;

    @Transactional(readOnly = true)
    public PageResponse<AdminUserResponse> users(String q, int page, int size) {
        String term = q == null ? "" : q.trim();
        var pageable = Pagination.of(page, size, Sort.by("id").descending());
        return PageResponse.from(userRepository
                .findByNomContainingIgnoreCaseOrEmailContainingIgnoreCase(term, term, pageable)
                .map(AdminUserResponse::from));
    }

    @Transactional
    public AdminUserResponse setStatus(Long id, UserStatus statut) {
        User u = userRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "USER_NOT_FOUND", "Utilisateur introuvable"));
        if (u.getRole() == Role.ADMIN) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "ADMIN_PROTECTED", "Impossible de modifier un compte administrateur");
        }
        u.setStatut(statut);
        return AdminUserResponse.from(userRepository.save(u));
    }

    @Transactional(readOnly = true)
    public AdminStatsResponse stats() {
        BigDecimal volume = contributionRepository.sumPaid();
        return new AdminStatsResponse(
                userRepository.count(),
                userRepository.countByStatut(UserStatus.SUSPENDU),
                daretRepository.count(),
                daretRepository.countByStatut(DaretStatus.EN_COURS),
                volume == null ? BigDecimal.ZERO : volume);
    }
}
