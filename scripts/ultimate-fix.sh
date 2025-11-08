#!/bin/bash

echo "🚀 CORRECTION ULTIME POUR SPRING BOOT DASHBOARD"

echo ""
echo "ÉTAPE 1: Arrêt de tous les processus..."
sudo pkill -f "java.*spring" 2>/dev/null || true
sudo pkill -f "mvn" 2>/dev/null || true

echo "ÉTAPE 2: Libération des fichiers verrouillés..."
~/projet-esante-cmr/scripts/free-locked-files.sh

echo ""
echo "ÉTAPE 3: Vérification des projets Maven..."
~/projet-esante-cmr/scripts/check-maven-projects.sh

echo ""
echo "ÉTAPE 4: Reconstruction complète..."
~/projet-esante-cmr/scripts/force-compile-all.sh

echo ""
echo "ÉTAPE 5: Configuration VS Code finale..."

# Recréer la configuration workspace
cat > ~/projet-esante-cmr/esante-cmr.code-workspace << 'EOF'
{
  "folders": [
    {"name": "📁 Projet eSantéCmr", "path": "."},
    {"name": "🔐 Authentification", "path": "./service-authentification"},
    {"name": "🏥 Patient", "path": "./service-patient"},
    {"name": "🩺 Consultation", "path": "./service-consultation"},
    {"name": "💰 Facturation", "path": "./service-facturation"},
    {"name": "🔬 Laboratoire", "path": "./service-laboratoire"},
    {"name": "📧 Notification", "path": "./service-notification"},
    {"name": "📊 Statistique", "path": "./service-statistique"}
  ],
  "settings": {
    "java.compile.nullAnalysis.mode": "automatic",
    "java.configuration.updateBuildConfiguration": "automatic",
    "spring-boot.dashboards.enableNativeSupport": true
  }
}
