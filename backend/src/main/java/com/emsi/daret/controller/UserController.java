package com.emsi.daret.controller;

import com.emsi.daret.dto.ChangePasswordRequest;
import com.emsi.daret.dto.UpdateProfileRequest;
import com.emsi.daret.dto.UserResponse;
import com.emsi.daret.entity.User;
import com.emsi.daret.exception.ApiException;
import com.emsi.daret.repository.UserRepository;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

@Tag(name = "Profil")
@RestController
@RequestMapping("/api/v1/users")
@RequiredArgsConstructor
public class UserController {
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    @GetMapping("/me")
    public UserResponse me(Authentication auth) {
        return UserResponse.from(current(auth));
    }

    @PutMapping("/me")
    public UserResponse update(Authentication auth, @Valid @RequestBody UpdateProfileRequest req) {
        User user = current(auth);
        user.setNom(req.nom().trim());
        user.setTelephone(req.telephone());
        return UserResponse.from(userRepository.save(user));
    }

    @PutMapping("/me/password")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void changePassword(Authentication auth, @Valid @RequestBody ChangePasswordRequest req) {
        User user = current(auth);
        if (!passwordEncoder.matches(req.ancienMotDePasse(), user.getMotDePasse())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "BAD_PASSWORD", "L'ancien mot de passe est incorrect");
        }
        user.setMotDePasse(passwordEncoder.encode(req.nouveauMotDePasse()));
        userRepository.save(user);
    }

    private User current(Authentication auth) {
        return userRepository.findByEmail(auth.getName())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "USER_NOT_FOUND", "Utilisateur introuvable"));
    }
}
