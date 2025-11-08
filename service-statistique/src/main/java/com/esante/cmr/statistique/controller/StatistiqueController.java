package com.esante.cmr.statistique.controller;

import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api")
public class StatistiqueController {
    
    @GetMapping("/status")
    public Map<String, String> getStatus() {
        return Map.of(
            "service", "Statistique",
            "status", "OK",
            "port", "8087",
            "message", "Service Statistique eSantéCmr en cours d'exécution"
        );
    }
    
    @GetMapping("/test")
    public String test() {
        return "Service Statistique fonctionne!";
    }
}
