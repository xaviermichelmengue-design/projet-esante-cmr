#!/bin/bash

echo "🚀 Déploiement eSantéCmr avec Monitoring Actuator..."

build_and_deploy_service() {
    local service_name=$1
    local port=$2
    local display_name=$3
    
    echo "🔨 Construction de $display_name..."
    cd ~/projet-esante-cmr/$service_name
    
    # Compilation
    if sudo mvn clean compile; then
        echo "   ✅ Compilation réussie"
    else
        echo "   ❌ Échec compilation $display_name"
        return 1
    fi
    
    # Packaging
    if sudo mvn package -DskipTests; then
        echo "   ✅ Packaging réussi"
    else
        echo "   ❌ Échec packaging $display_name"
        return 1
    fi
    
    # Construction image Docker
    if sudo docker build -t esante-cmr/${service_name}:1.0.0 .; then
        echo "   ✅ Image Docker construite"
    else
        echo "   ❌ Erreur construction image $display_name"
        return 1
    fi
    
    # Arrêt ancien conteneur
    sudo docker stop $service_name 2>/dev/null || true
    sudo docker rm $service_name 2>/dev/null || true
    
    # Démarrage nouveau conteneur
    if sudo docker run -d -p $port:$port --name $service_name --network docker_esante-network esante-cmr/${service_name}:1.0.0; then
        echo "   ✅ $display_name démarré sur le port $port"
    else
        echo "   ❌ Erreur démarrage $display_name"
        return 1
    fi
    
    return 0
}

echo "📦 Construction et déploiement des services..."

# Service Authentification
build_and_deploy_service "service-authentification" "8081" "Authentification"

# Attendre un peu
sleep 5

# Service Patient
build_and_deploy_service "service-patient" "8082" "Patient"

# Service Consultation
build_and_deploy_service "service-consultation" "8083" "Consultation"

echo ""
echo "⏳ Attente du démarrage des services..."
sleep 10

echo ""
echo "🔍 Vérification des services..."
sudo docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

echo ""
echo "📊 TEST DES ENDPOINTS ACTUATOR:"
echo "================================"

services=(
    "Authentification:8081"
    "Patient:8082" 
    "Consultation:8083"
)

for service in "${services[@]}"; do
    IFS=':' read -r name port <<< "$service"
    echo ""
    echo "🔧 $name (Port $port):"
    echo "   Health:   http://localhost:$port/actuator/health"
    echo "   Info:     http://localhost:$port/actuator/info"
    echo "   Metrics:  http://localhost:$port/actuator/metrics"
    echo "   Test API: http://localhost:$port/api/test"
    echo "   Status:   http://localhost:$port/api/status"
done

echo ""
echo "🎉 DÉPLOIEMENT TERMINÉ!"
echo "======================="
echo "🌐 ACCÈS AUX SERVICES:"
echo "   🔐 Authentification: http://localhost:8081"
echo "   🏥 Patient:          http://localhost:8082"
echo "   🩺 Consultation:     http://localhost:8083"
echo ""
echo "📈 MONITORING:"
echo "   Chaque service expose /actuator/health pour la santé"
echo "   Chaque service expose /actuator/info pour les informations"
echo ""
echo "📋 Pour vérifier les logs:"
echo "   sudo docker logs service-authentification"
echo "   sudo docker logs service-patient" 
echo "   sudo docker logs service-consultation"
