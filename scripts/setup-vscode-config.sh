#!/bin/bash

echo "🔧 CONFIGURATION VS CODE POUR TOUS LES SERVICES SPRING BOOT"

SERVICES=(
    "service-authentification:8081:Authentification"
    "service-patient:8082:Patient"
    "service-consultation:8083:Consultation" 
    "service-facturation:8084:Facturation"
    "service-laboratoire:8085:Laboratoire"
    "service-notification:8086:Notification"
    "service-statistique:8087:Statistique"
)

# Configuration pour chaque service
for service_info in "${SERVICES[@]}"; do
    IFS=':' read -r service port name <<< "$service_info"
    
    echo "🔧 Configuration de $name..."
    
    # Créer le dossier .vscode
    mkdir -p ~/projet-esante-cmr/$service/.vscode
    
    # Créer le fichier settings.json
    cat > ~/projet-esante-cmr/$service/.vscode/settings.json << SETTINGSEOF
{
  "java.configuration.updateBuildConfiguration": "automatic",
  "java.compile.nullAnalysis.mode": "automatic",
  "spring-boot.dashboards": [
    {
      "name": "eSantéCmr - $name",
      "projectName": "$service",
      "port": $port
    }
  ]
}
SETTINGSEOF
    
    # Ajouter le fichier .project si nécessaire pour une meilleure détection
    cat > ~/projet-esante-cmr/$service/.project << PROJECTEOF
<?xml version="1.0" encoding="UTF-8"?>
<projectDescription>
    <name>$service</name>
    <comment></comment>
    <projects>
    </projects>
    <buildSpec>
        <buildCommand>
            <name>org.eclipse.jdt.core.javabuilder</name>
        </buildCommand>
        <buildCommand>
            <name>org.springframework.ide.eclipse.boot.validation.springbootbuilder</name>
        </buildCommand>
    </buildSpec>
    <natures>
        <nature>org.eclipse.jdt.core.javanature</nature>
        <nature>org.springframework.ide.eclipse.boot.springbootnature</nature>
    </natures>
</projectDescription>
PROJECTEOF

    echo "✅ $name configuré pour VS Code"
done

echo ""
echo "🎉 CONFIGURATION TERMINÉE!"
echo ""
echo "📋 INSTRUCTIONS POUR VS CODE:"
echo "=============================="
echo "1. Ouvrez VS Code"
echo "2. Installez les extensions recommandées:"
echo "   - Extension Pack for Java"
echo "   - Spring Boot Extension Pack" 
echo "   - Spring Boot Dashboard"
echo "3. Ouvrez le workspace: ~/projet-esante-cmr/esante-cmr.code-workspace"
echo "4. Ouvrez le Spring Boot Dashboard (Ctrl+Shift+P -> 'Spring Boot Dashboard')"
echo "5. Vous devriez voir tous vos services Spring Boot!"
echo ""
echo "🔧 SERVICES CONFIGURÉS:"
for service_info in "${SERVICES[@]}"; do
    IFS=':' read -r service port name <<< "$service_info"
    echo "   ✅ $name - Port $port"
done
