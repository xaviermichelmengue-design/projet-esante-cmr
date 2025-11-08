#!/bin/bash

echo "📦 INSTALLATION DES DÉPENDANCES MAVEN POUR TOUS LES SERVICES"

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
echo "🔧 COMPILATION ET INSTALLATION:"
echo "================================"

for service in "${SERVICES[@]}"; do
    echo ""
    echo "🏗️  Traitement de $service..."
    
    cd ~/projet-esante-cmr/$service
    
    if [ ! -f "pom.xml" ]; then
        echo "❌ pom.xml manquant - skip"
        continue
    fi
    
    # Nettoyer et compiler
    echo "📝 Compilation de $service..."
    if mvn clean compile -DskipTests; then
        echo "✅ $service - Compilation réussie"
    else
        echo "❌ $service - Échec compilation"
        continue
    fi
    
    # Package
    echo "📦 Packaging de $service..."
    if mvn package -DskipTests; then
        echo "✅ $service - Packaging réussi"
    else
        echo "❌ $service - Échec packaging"
    fi
    
    # Installer dans le repository local Maven
    echo "📥 Installation dans le repository local..."
    if mvn install -DskipTests; then
        echo "✅ $service - Installation Maven réussie"
    else
        echo "⚠️  $service - Installation Maven échouée (peut être normal)"
    fi
done

echo ""
echo "🎉 INSTALLATION DES DÉPENDANCES TERMINÉE!"
echo ""
echo "📋 STATUT DES SERVICES:"
for service in "${SERVICES[@]}"; do
    if [ -f ~/projet-esante-cmr/$service/target/*.jar ]; then
        echo "✅ $service - JAR disponible"
    else
        echo "❌ $service - JAR manquant"
    fi
done
