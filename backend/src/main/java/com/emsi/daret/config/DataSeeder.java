package com.emsi.daret.config;

import com.emsi.daret.entity.User;
import com.emsi.daret.enums.Role;
import com.emsi.daret.enums.UserStatus;
import com.emsi.daret.repository.UserRepository;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.crypto.password.PasswordEncoder;

@Slf4j
@Configuration
public class DataSeeder {
    @Bean
    CommandLineRunner seedAdmin(UserRepository users, PasswordEncoder encoder,
                                @Value("${app.admin.email}") String email,
                                @Value("${app.admin.password}") String password) {
        return args -> {
            if (email.isBlank() || password.isBlank() || users.existsByEmail(email)) {
                return;
            }
            users.save(User.builder()
                    .nom("Administrateur")
                    .email(email)
                    .motDePasse(encoder.encode(password))
                    .role(Role.ADMIN)
                    .statut(UserStatus.ACTIF)
                    .build());
            log.info("Compte administrateur créé : {}", email);
        };
    }
}
