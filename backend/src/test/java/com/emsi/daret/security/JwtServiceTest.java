package com.emsi.daret.security;

import org.junit.jupiter.api.Test;

import java.util.Arrays;
import java.util.Base64;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class JwtServiceTest {

    private JwtService service(long expirationMs) {
        byte[] key = new byte[32];
        Arrays.fill(key, (byte) 7);
        return new JwtService(Base64.getEncoder().encodeToString(key), expirationMs);
    }

    @Test
    void tokenGenereEstValideEtContientLEmail() {
        JwtService s = service(60_000);
        String token = s.generate("amine@emsi.ma", "MEMBRE");
        assertTrue(s.isValid(token));
        assertEquals("amine@emsi.ma", s.extractSubject(token));
    }

    @Test
    void tokenModifieEstRefuse() {
        JwtService s = service(60_000);
        assertFalse(s.isValid(s.generate("amine@emsi.ma", "MEMBRE") + "x"));
    }

    @Test
    void tokenExpireEstRefuse() {
        JwtService s = service(-1000);
        assertFalse(s.isValid(s.generate("amine@emsi.ma", "MEMBRE")));
    }
}
