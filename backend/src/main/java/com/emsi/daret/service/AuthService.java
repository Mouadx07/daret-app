package com.emsi.daret.service;

import com.emsi.daret.dto.AuthResponse;
import com.emsi.daret.dto.LoginRequest;
import com.emsi.daret.dto.RegisterRequest;
import com.emsi.daret.dto.UserResponse;
import com.emsi.daret.entity.User;
import com.emsi.daret.enums.Role;
import com.emsi.daret.enums.UserStatus;
import com.emsi.daret.exception.ApiException;
import com.emsi.daret.repository.UserRepository;
import com.emsi.daret.security.JwtService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class AuthService {
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;

    @Transactional
    public AuthResponse register(RegisterRequest req) {
        String email = req.email().trim().toLowerCase();
        if (userRepository.existsByEmail(email)) {
            throw new ApiException(HttpStatus.CONFLICT, "EMAIL_EXISTS", "Cet e-mail est déjà utilisé");
        }
        User user = userRepository.save(User.builder()
                .nom(req.nom().trim())
                .email(email)
                .motDePasse(passwordEncoder.encode(req.motDePasse()))
                .telephone(req.telephone())
                .role(Role.MEMBRE)
                .statut(UserStatus.ACTIF)
                .build());
        return toResponse(user);
    }

    @Transactional(readOnly = true)
    public AuthResponse login(LoginRequest req) {
        User user = userRepository.findByEmail(req.email().trim().toLowerCase())
                .filter(u -> passwordEncoder.matches(req.motDePasse(), u.getMotDePasse()))
                .orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "BAD_CREDENTIALS",
                        "E-mail ou mot de passe incorrect"));
        if (user.getStatut() != UserStatus.ACTIF) {
            throw new ApiException(HttpStatus.FORBIDDEN, "ACCOUNT_SUSPENDED", "Ce compte est suspendu");
        }
        return toResponse(user);
    }

    private AuthResponse toResponse(User user) {
        String token = jwtService.generate(user.getEmail(), user.getRole().name());
        return AuthResponse.bearer(token, UserResponse.from(user));
    }
}
