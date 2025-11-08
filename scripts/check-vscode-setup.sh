#!/bin/bash

echo "🔍 VÉRIFICATION DE LA CONFIGURATION VS CODE"

echo ""
echo "📁 STRUCTURE DES FICHIERS:"
echo "=========================="

# Vérifier que tous les fichiers de configuration existent
CONFIG_FILES=(
    ".vscode/settings.json"
    ".vscode/launch.json" 
    "esante-cmr.code-workspace"
)

for file in "${CONFIG_FILES[@]}"; do
    if [ -f ~/projet-esante-cmr/$file ]; then
        echo "✅ $file"
    else
        echo "❌ $file - MANQUANT"
    fi
done

echo ""
echo "🏗️ SERVICES SPRING BOOT:"
echo "========================"

SERVICES=(
    "service-authentification"
    "service-patient"
    "service-consultation"
    "service-facturation" 
    "service-laboratoire"
    "service-notification"
    "service-statistique"
)

for service in "${SERVICES[@]}"; do
    if [ -f ~/projet-esante-cmr/$service/pom.xml ]; then
        echo "✅ $service - Projet Maven détecté"
    else
        echo "❌ $service - Projet Maven NON détecté"
    fi
    
    if [ -f ~/projet-esante-cmr/$service/.vscode/settings.json ]; then
        echo "  ✅ Configuration VS Code présente"
    else
        echo "  ❌ Configuration VS Code manquante"
    fi
done

echo ""
echo "🎯 CONSEILS POUR VS CODE:"
echo "========================"
echo "1. Ouvrez le workspace: esante-cmr.code-workspace"
echo "2. Attendez que Maven importe tous les projets"
echo "3. Ouvrez le Spring Boot Dashboard (Ctrl+Shift+P)"
echo "4. Vous devriez voir 7 services Spring Boot"
echo "5. Vous pouvez lancer/déboguer chaque service individuellement"
echo ""
echo "�� POUR DÉMARRER UN SERVICE:"
echo "============================"
echo "- Clic droit sur le service dans Spring Boot Dashboard -> Start"
echo "- Ou utilisez les configurations de debug dans launch.json"
echo "- Ou exécutez: mvn spring-boot:run dans le terminal"
