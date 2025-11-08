#!/bin/bash

echo "🔧 CORRECTION DES NOMS DE FICHIERS JAVA"

fix_service_filenames() {
    local service=$1
    local class_name=$2
    
    echo ""
    echo "🔧 Correction de $service..."
    cd ~/projet-esante-cmr/$service
    
    # Supprimer les fichiers avec des noms incorrects (minuscules)
    find src/main/java -name "*application.java" -type f | while read file; do
        if [[ "$file" =~ [a-z]Application\.java$ ]]; then
            echo "🗑️  Suppression: $file"
            rm -f "$file"
        fi
    done
    
    # Vérifier si la classe principale existe, sinon la créer
    main_class="src/main/java/com/esante/cmr/${service#service-}/${class_name}Application.java"
    if [ ! -f "$main_class" ]; then
        echo "📝 Création de $main_class"
        mkdir -p "$(dirname "$main_class")"
        cat > "$main_class" << APPEOF
package com.esante.cmr.${service#service-};

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class ${class_name}Application {
    public static void main(String[] args) {
        SpringApplication.run(${class_name}Application.class, args);
    }
}
APPEOF
    fi
    
    # Vérifier si le contrôleur existe, sinon le créer
    controller_dir="src/main/java/com/esante/cmr/${service#service-}/controller"
    mkdir -p "$controller_dir"
    
    controller_file="$controller_dir/${class_name}Controller.java"
    if [ ! -f "$controller_file" ]; then
        echo "📝 Création de $controller_file"
        cat > "$controller_file" << CONTROLLEREOF
package com.esante.cmr.${service#service-}.controller;

import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api")
public class ${class_name}Controller {
    
    @GetMapping("/status")
    public Map<String, String> getStatus() {
        return Map.of(
            "service", "${class_name}",
            "status", "OK",
            "port", "$(grep "server.port" src/main/resources/application.properties 2>/dev/null | cut -d'=' -f2 || echo "8080")",
            "message", "Service ${class_name} eSantéCmr en cours d'exécution"
        );
    }
    
    @GetMapping("/test")
    public String test() {
        return "Service ${class_name} fonctionne!";
    }
}
CONTROLLEREOF
    fi
    
    # Compiler
    echo "🔨 Compilation de $service..."
    if ./mvnw clean compile -DskipTests; then
        echo "✅ $service - Compilation réussie"
        
        if ./mvnw package -DskipTests; then
            echo "✅ $service - Packaging réussi"
        else
            echo "❌ $service - Échec packaging"
        fi
    else
        echo "❌ $service - Échec compilation"
    fi
}

# Corriger tous les services
fix_service_filenames "service-patient" "Patient"
fix_service_filenames "service-consultation" "Consultation" 
fix_service_filenames "service-facturation" "Facturation"
fix_service_filenames "service-laboratoire" "Laboratoire"
fix_service_filenames "service-notification" "Notification"
fix_service_filenames "service-statistique" "Statistique"

echo ""
echo "🐳 CONSTRUCTION DES IMAGES DOCKER..."
for service in service-patient service-consultation service-facturation service-laboratoire service-notification service-statistique; do
    echo ""
    echo "🔨 Construction de $service..."
    cd ~/projet-esante-cmr/$service
    
    if ls target/*.jar > /dev/null 2>&1; then
        if sudo docker build -t esante-cmr/${service}:1.0.0 .; then
            echo "✅ $service - Image Docker créée"
        else
            echo "❌ $service - Échec construction Docker"
        fi
    else
        echo "⚠️  $service - JAR manquant"
    fi
done

echo ""
echo "🎉 CORRECTION DES NOMS TERMINÉE!"
