package com.esante.cmr.patient.controller;

import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api")
public class PatientController {
    
    @GetMapping("/status")
    public Map<String, String> getStatus() {
        return Map.of(
            "service", "Patient",
            "status", "OK",
            "port", "8082",
            "message", "Service Patient eSantéCmr en cours d'exécution"
        );
    }
    
    @GetMapping("/test")
    public String test() {
        return "Service Patient fonctionne!";
    }
}
