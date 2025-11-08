#!/bin/bash

echo "🔧 CORRECTION ET RECOMPILATION DES SERVICES"

# Liste des services à corriger
services=("service-facturation" "service-laboratoire" "service-notification" "service-statistique")

for service in "${services[@]}"; do
    echo ""
    echo "🔨 Correction de $service..."
    cd ~/projet-esante-cmr/$service
    
    # Nom de classe sans trait d'union
    service_name_clean=$(echo ${service#service-} | sed 's/-//g')
    
    # Recréer la structure correctement
    mkdir -p src/main/java/com/esante/cmr/${service#service-}
    mkdir -p src/main/java/com/esante/cmr/${service#service-}/controller
    mkdir -p src/main/resources
    
    # Classe principale CORRECTE
    cat > src/main/java/com/esante/cmr/${service#service-}/${service_name_clean^}.java << APPEOF
package com.esante.cmr.${service#service-};

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class ${service_name_clean^} {
    public static void main(String[] args) {
        SpringApplication.run(${service_name_clean^}.class, args);
    }
}
APPEOF

    # Contrôleur CORRECT
    cat > src/main/java/com/esante/cmr/${service#service-}/controller/${service_name_clean^}Controller.java << CONTROLLEREOF
package com.esante.cmr.${service#service-}.controller;

import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api")
public class ${service_name_clean^}Controller {
    
    @GetMapping("/status")
    public Map<String, String> getStatus() {
        return Map.of(
            "service", "${service_name_clean^}",
            "status", "OK",
            "port", "$(grep "server.port" src/main/resources/application.properties | cut -d'=' -f2)",
            "message", "Service ${service_name_clean^} eSantéCmr en cours d'exécution"
        );
    }
    
    @GetMapping("/test")
    public String test() {
        return "Service ${service_name_clean^} fonctionne!";
    }
}
CONTROLLEREOF

    echo "✅ $service - Structure corrigée"
    
    # Recompilation
    echo "🔨 Recompilation de $service..."
    if sudo mvn clean compile -DskipTests; then
        echo "✅ $service - Compilation réussie"
        
        if sudo mvn package -DskipTests; then
            echo "✅ $service - Packaging réussi"
        else
            echo "❌ $service - Échec packaging"
        fi
    else
        echo "❌ $service - Échec compilation"
        # Afficher les erreurs
        echo "📋 Dernières erreurs:"
        tail -20 target/surefire-reports/*.txt 2>/dev/null || echo "Aucun rapport d'erreur"
    fi
done

echo ""
echo "🐳 CONSTRUCTION DES IMAGES DOCKER..."
for service in "${services[@]}"; do
    echo ""
    echo "🔨 Construction de $service..."
    cd ~/projet-esante-cmr/$service
    if sudo docker build -t esante-cmr/${service}:1.0.0 .; then
        echo "✅ $service - Image Docker créée"
    else
        echo "❌ $service - Échec construction Docker"
    fi
done

echo ""
echo "🎉 CORRECTION TERMINÉE!"
