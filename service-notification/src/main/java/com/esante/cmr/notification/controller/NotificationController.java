package com.esante.cmr.notification.controller;

import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api")
public class NotificationController {
    
    @GetMapping("/status")
    public Map<String, String> getStatus() {
        return Map.of(
            "service", "Notification",
            "status", "OK",
            "port", "8086",
            "message", "Service Notification eSantéCmr en cours d'exécution"
        );
    }
    
    @GetMapping("/test")
    public String test() {
        return "Service Notification fonctionne!";
    }
}
