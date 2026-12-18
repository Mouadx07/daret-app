package com.emsi.daret.service;

import com.emsi.daret.entity.User;
import com.emsi.daret.exception.ApiException;
import com.emsi.daret.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
public class UserLookup {
    private final UserRepository userRepository;

    public User byEmail(String email) {
        return userRepository.findByEmail(email)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "USER_NOT_FOUND", "Utilisateur introuvable"));
    }
}
