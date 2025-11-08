#!/bin/bash

echo "🚀 CORRECTION COMPLÈTE POUR TOUS LES SERVICES SPRING BOOT"

echo ""
echo "ÉTAPE 1: Vérification et correction des services..."
~/projet-esante-cmr/scripts/fix-all-services.sh

echo ""
echo "ÉTAPE 2: Installation des dépendances Maven..."
~/projet-esante-cmr/scripts/install-all-dependencies.sh

echo ""
echo "ÉTAPE 3: Configuration VS Code avancée..."
~/projet-esante-cmr/scripts/setup-advanced-vscode.sh

echo ""
echo "🎉 CORRECTION TERMINÉE!"
echo ""
echo "🔍 POUR VÉRIFIER:"
echo "================="
echo "1. Fermez VS Code"
echo "2. Rouvrez: esante-cmr.code-workspace" 
echo "3. Ouvrez Spring Boot Dashboard"
echo "4. Vous devriez voir 7 services:"
echo "   - �� Authentification (8081)"
echo "   - 🏥 Patient (8082)"
echo "   - 🩺 Consultation (8083)"
echo "   - 💰 Facturation (8084)"
echo "   - 🔬 Laboratoire (8085)"
echo "   - 📧 Notification (8086)"
echo "   - 📊 Statistique (8087)"
echo ""
echo "⚠️  Si des services manquent encore:"
echo "   - Vérifiez que chaque service a un pom.xml valide"
echo "   - Vérifiez que Maven a importé tous les projets"
echo "   - Redémarrez VS Code complètement"
