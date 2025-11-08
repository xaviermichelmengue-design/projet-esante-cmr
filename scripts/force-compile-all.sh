#!/bin/bash

echo "🏗️ COMPILATION FORCÉE DE TOUS LES SERVICES"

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
echo "🔧 COMPILATION AVEC GESTION D'ERREURS:"
echo "======================================"

for service in "${SERVICES[@]}"; do
    echo ""
    echo "🏗️  Compilation de $service..."
    
    cd ~/projet-esante-cmr/$service
    
    if [ ! -f "pom.xml" ]; then
        echo "❌ pom.xml manquant - skip"
        continue
    fi
    
    # Nettoyer manuellement d'abord
    echo "🧹 Nettoyage manuel..."
    rm -rf target/
    mkdir -p target/classes
    
    # Compiler sans nettoyage Maven d'abord
    echo "📝 Compilation directe..."
    if mvn compile -DskipTests -Dmaven.clean.skip=true; then
        echo "✅ $service - Compilation réussie"
    else
        echo "🔄 Tentative avec nettoyage forcé..."
        # Forcer le nettoyage
        sudo rm -rf target/
        mkdir -p target/classes
        if mvn compile -DskipTests; then
            echo "✅ $service - Compilation réussie après nettoyage forcé"
        else
            echo "❌ $service - Échec compilation même après nettoyage"
            echo "💡 Tentative de compilation simple..."
            # Dernière tentative avec compilation basique
            javac -cp "$(find ~/.m2/repository -name '*.jar' | tr '\n' ':')target/classes" \
                  -d target/classes \
                  src/main/java/com/esante/cmr/*/*.java 2>/dev/null && \
            echo "✅ $service - Compilation Java directe réussie" || \
            echo "❌ $service - Échec compilation complète"
        fi
    fi
    
    # Package
    echo "📦 Packaging de $service..."
    if mvn package -DskipTests -Dmaven.test.skip=true; then
        echo "✅ $service - Packaging réussi"
    else
        echo "⚠️  $service - Packaging échoué, continuation..."
    fi
done

echo ""
echo "📊 RAPPORT FINAL:"
echo "================="
for service in "${SERVICES[@]}"; do
    if [ -f ~/projet-esante-cmr/$service/target/*.jar ]; then
        echo "✅ $service - JAR disponible"
    else
        echo "❌ $service - JAR manquant"
    fi
done
