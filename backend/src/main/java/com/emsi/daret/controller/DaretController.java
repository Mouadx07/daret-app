package com.emsi.daret.controller;

import com.emsi.daret.dto.*;
import com.emsi.daret.enums.DaretStatus;
import com.emsi.daret.enums.Periodicite;
import com.emsi.daret.service.DaretService;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@Tag(name = "Darets")
@RestController
@RequestMapping("/api/v1/darets")
@RequiredArgsConstructor
public class DaretController {
    private final DaretService daretService;

    @PostMapping
    public ResponseEntity<DaretResponse> create(Authentication auth, @Valid @RequestBody CreateDaretRequest req) {
        return ResponseEntity.status(HttpStatus.CREATED).body(daretService.create(auth.getName(), req));
    }

    @GetMapping
    public PageResponse<DaretResponse> list(Authentication auth,
                                            @RequestParam(required = false) String q,
                                            @RequestParam(required = false) DaretStatus statut,
                                            @RequestParam(required = false) Periodicite periodicite,
                                            @RequestParam(defaultValue = "0") int page,
                                            @RequestParam(defaultValue = "10") int size) {
        return daretService.list(auth.getName(), q, statut, periodicite, page, size);
    }

    @GetMapping("/{id}")
    public DaretResponse get(Authentication auth, @PathVariable Long id) {
        return daretService.get(auth.getName(), id);
    }

    @PutMapping("/{id}")
    public DaretResponse update(Authentication auth, @PathVariable Long id, @Valid @RequestBody CreateDaretRequest req) {
        return daretService.update(auth.getName(), id, req);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void cancel(Authentication auth, @PathVariable Long id) {
        daretService.cancel(auth.getName(), id);
    }

    @PostMapping("/join")
    public ResponseEntity<MemberResponse> join(Authentication auth, @Valid @RequestBody JoinRequest req) {
        return ResponseEntity.status(HttpStatus.CREATED).body(daretService.join(auth.getName(), req.code()));
    }

    @GetMapping("/{id}/members")
    public List<MemberResponse> members(Authentication auth, @PathVariable Long id) {
        return daretService.members(auth.getName(), id);
    }

    @PutMapping("/{id}/members/{memberId}/status")
    public MemberResponse updateMemberStatus(Authentication auth, @PathVariable Long id, @PathVariable Long memberId,
                                             @Valid @RequestBody MemberStatusRequest req) {
        return daretService.updateMemberStatus(auth.getName(), id, memberId, req.statut());
    }

    @DeleteMapping("/{id}/members/{memberId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void removeMember(Authentication auth, @PathVariable Long id, @PathVariable Long memberId) {
        daretService.removeMember(auth.getName(), id, memberId);
    }

    @PostMapping("/{id}/leave")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void leave(Authentication auth, @PathVariable Long id) {
        daretService.leave(auth.getName(), id);
    }

    @PostMapping("/{id}/draw")
    public DrawResponse draw(Authentication auth, @PathVariable Long id) {
        return daretService.draw(auth.getName(), id);
    }

    @PutMapping("/{id}/order")
    public DrawResponse order(Authentication auth, @PathVariable Long id, @Valid @RequestBody OrderRequest req) {
        return daretService.setOrder(auth.getName(), id, req.membershipIds());
    }

    @GetMapping("/{id}/cycles")
    public List<CycleResponse> cycles(Authentication auth, @PathVariable Long id) {
        return daretService.cycles(auth.getName(), id);
    }
}
