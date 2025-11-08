package com.esante.cmr.facturation.controller;

import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api")
public class FacturationController {
    
    @GetMapping("/status")
    public Map<String, String> getStatus() {
        return Map.of(
            "service", "Facturation",
            "status", "OK",
            "port", "8084",
            "message", "Service Facturation eSantéCmr en cours d'exécution"
        );
    }
    
    @GetMapping("/test")
    public String test() {
        return "Service Facturation fonctionne!";
    }
}
