package com.esante.cmr.laboratoire.controller;

import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api")
public class LaboratoireController {
    
    @GetMapping("/status")
    public Map<String, String> getStatus() {
        return Map.of(
            "service", "Laboratoire",
            "status", "OK",
            "port", "8085",
            "message", "Service Laboratoire eSantéCmr en cours d'exécution"
        );
    }
    
    @GetMapping("/test")
    public String test() {
        return "Service Laboratoire fonctionne!";
    }
}
