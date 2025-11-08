package com.esante.cmr.authentification.controller;

import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api/auth")
public class AuthController {
    
    @PostMapping("/login")
    public Map<String, String> login(@RequestBody Map<String, String> credentials) {
        return Map.of(
            "status", "success",
            "message", "Login simulé pour " + credentials.get("email"),
            "token", "jwt-simulated-token"
        );
    }
    
    @PostMapping("/register") 
    public Map<String, String> register(@RequestBody Map<String, String> user) {
        return Map.of(
            "status", "success",
            "message", "Utilisateur " + user.get("email") + " créé",
            "userId", "12345"
        );
    }
    
    @GetMapping("/test")
    public String test() {
        return "Service Authentification fonctionne!";
    }
}
