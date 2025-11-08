package com.esante.cmr.consultation.controller;

import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api")
public class ConsultationController {
    
    @GetMapping("/status")
    public Map<String, String> getStatus() {
        return Map.of(
            "service", "Consultation",
            "status", "OK",
            "port", "8083",
            "message", "Service Consultation eSantéCmr en cours d'exécution"
        );
    }
    
    @GetMapping("/test")
    public String test() {
        return "Service Consultation fonctionne!";
    }
}
