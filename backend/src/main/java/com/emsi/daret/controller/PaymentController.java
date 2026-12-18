package com.emsi.daret.controller;

import com.emsi.daret.dto.ContributionResponse;
import com.emsi.daret.dto.PageResponse;
import com.emsi.daret.dto.ReceiptResponse;
import com.emsi.daret.enums.PaymentStatus;
import com.emsi.daret.service.PaymentService;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@Tag(name = "Cotisations")
@RestController
@RequestMapping("/api/v1")
@RequiredArgsConstructor
public class PaymentController {
    private final PaymentService paymentService;

    @PostMapping("/cycles/{id}/contributions")
    public ResponseEntity<ContributionResponse> pay(Authentication auth, @PathVariable Long id) {
        return ResponseEntity.status(HttpStatus.CREATED).body(paymentService.pay(auth.getName(), id));
    }

    @PostMapping("/cycles/{id}/close")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void close(Authentication auth, @PathVariable Long id, @RequestParam(defaultValue = "false") boolean force) {
        paymentService.close(auth.getName(), id, force);
    }

    @GetMapping("/contributions/me")
    public PageResponse<ContributionResponse> mine(Authentication auth,
                                                   @RequestParam(required = false) PaymentStatus statut,
                                                   @RequestParam(defaultValue = "0") int page,
                                                   @RequestParam(defaultValue = "10") int size) {
        return paymentService.mine(auth.getName(), statut, page, size);
    }

    @GetMapping("/contributions/{id}/receipt")
    public ReceiptResponse receipt(Authentication auth, @PathVariable Long id) {
        return paymentService.receipt(auth.getName(), id);
    }

    @GetMapping("/receipts/verify/{code}")
    public ReceiptResponse verify(@PathVariable String code) {
        return paymentService.verify(code);
    }
}
