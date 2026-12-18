package com.emsi.daret.controller;

import com.emsi.daret.dto.SignalementRequest;
import com.emsi.daret.dto.SignalementResponse;
import com.emsi.daret.service.SignalementService;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@Tag(name = "Signalements")
@RestController
@RequestMapping("/api/v1/reports")
@RequiredArgsConstructor
public class ReportController {
    private final SignalementService signalementService;

    @PostMapping
    public ResponseEntity<SignalementResponse> create(Authentication auth, @Valid @RequestBody SignalementRequest req) {
        return ResponseEntity.status(HttpStatus.CREATED).body(signalementService.create(auth.getName(), req));
    }
}
