#!/bin/bash

echo "🔍 VÉRIFICATION DES PROJETS MAVEN"

SERVICES=(
    "service-authentification"
    "service-patient"
    "service-consultation"
    "service-facturation"
    "service-laboratoire"
    "service-notification"
    "service-statistique"
)

echo ""
echo "📋 VÉRIFICATION DE CHAQUE SERVICE:"
echo "=================================="

for service in "${SERVICES[@]}"; do
    echo ""
    echo "🔍 Analyse de $service..."
    
    cd ~/projet-esante-cmr/$service
    
    # Vérifier pom.xml
    if [ ! -f "pom.xml" ]; then
        echo "❌ pom.xml MANQUANT"
        continue
    fi
    
    echo "✅ pom.xml présent"
    
    # Vérifier structure
    if [ -d "src/main/java" ]; then
        java_files=$(find src/main/java -name "*.java" | wc -l)
        echo "✅ Sources Java: $java_files fichiers"
    else
        echo "❌ Dossier src/main/java manquant"
    fi
    
    # Vérifier classe principale
    main_class=$(find src/main/java -name "*Application.java" 2>/dev/null | head -1)
    if [ -n "$main_class" ]; then
        echo "✅ Classe principale: $(basename $main_class)"
    else
        echo "❌ Classe principale *Application.java manquante"
    fi
    
    # Vérifier target
    if [ -d "target" ]; then
        if [ -f "target/*.jar" ]; then
            echo "✅ JAR présent dans target/"
        else
            echo "⚠️  Dossier target présent mais JAR manquant"
        fi
    else
        echo "❌ Dossier target manquant"
    fi
    
    # Vérifier avec Maven
    echo "🔧 Vérification Maven..."
    if mvn validate -q 2>/dev/null; then
        echo "✅ Projet Maven valide"
    else
        echo "❌ Projet Maven invalide"
    fi
done

echo ""
echo "🎯 DIAGNOSTIC:"
echo "=============="
echo "Si des services montrent des erreurs:"
echo "1. Vérifiez que chaque service a une structure Spring Boot valide"
echo "2. Assurez-vous que chaque service a une classe *Application.java"
echo "3. Vérifiez que Maven peut compiler sans erreur"
echo "4. Redémarrez VS Code après corrections"
