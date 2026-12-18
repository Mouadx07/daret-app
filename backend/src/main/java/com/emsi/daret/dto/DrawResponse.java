package com.emsi.daret.dto;

import java.time.LocalDateTime;
import java.util.List;

public record DrawResponse(Long graine, LocalDateTime dateTirage, List<MemberResponse> ordre) {
}
