#!/bin/bash

echo "🚀 DÉPLOIEMENT COMPLET FINAL eSantéCmr"

# Tous les services avec leurs ports
ALL_SERVICES=(
    "service-authentification:8081:Authentification"
    "service-patient:8082:Patient"
    "service-consultation:8083:Consultation"
    "service-facturation:8084:Facturation"
    "service-laboratoire:8085:Laboratoire"
    "service-notification:8086:Notification"
    "service-statistique:8087:Statistique"
)

deploy_service() {
    local service=$1
    local port=$2
    local name=$3
    
    echo ""
    echo "�� Déploiement de $name..."
    
    # Vérifier si l'image existe
    if sudo docker images | grep -q "esante-cmr/$service"; then
        echo "✅ Image disponible: esante-cmr/$service"
        
        # Arrêter l'ancien conteneur
        sudo docker stop $service 2>/dev/null || true
        sudo docker rm $service 2>/dev/null || true
        
        # Démarrer le nouveau conteneur
        if sudo docker run -d -p $port:$port --name $service --network docker_esante-network esante-cmr/${service}:1.0.0; then
            echo "✅ $name - Démarré sur le port $port"
            return 0
        else
            echo "❌ $name - Erreur démarrage"
            return 1
        fi
    else
        echo "⚠️  $name - Image non disponible (esante-cmr/$service)"
        return 2
    fi
}

echo "📋 DÉPLOIEMENT DE TOUS LES SERVICES DISPONIBLES:"

# Déployer d'abord les services principaux
for service_info in "${ALL_SERVICES[@]}"; do
    IFS=':' read -r service port name <<< "$service_info"
    deploy_service "$service" "$port" "$name"
    sleep 3
done

echo ""
echo "⏳ Attente du démarrage complet..."
sleep 25

echo ""
echo "📊 ÉTAT FINAL DES CONTENEURS:"
sudo docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

echo ""
echo "🧪 TEST DE TOUS LES SERVICES:"
echo "=============================="

for service_info in "${ALL_SERVICES[@]}"; do
    IFS=':' read -r service port name <<< "$service_info"
    
    echo ""
    echo -n "🔧 $name (:$port): "
    
    # Vérifier si le conteneur est en cours d'exécution
    if sudo docker ps | grep -q "$service"; then
        # Tester l'endpoint health
        if curl -s --connect-timeout 5 http://localhost:$port/actuator/health > /dev/null; then
            echo "✅ EN LIGNE"
            
            # Test API supplémentaire
            api_test=$(curl -s http://localhost:$port/api/test 2>/dev/null)
            if [ -n "$api_test" ]; then
                echo "   API: $api_test"
            fi
        else
            echo "❌ HORS LIGNE (health inaccessible)"
        fi
    else
        echo "❌ CONTENEUR ARRÊTÉ"
    fi
done

echo ""
echo "🎉 DÉPLOIEMENT TERMINÉ!"
echo ""
echo "🌐 ARCHITECTURE MICROSERVICES COMPLÈTE:"
for service_info in "${ALL_SERVICES[@]}"; do
    IFS=':' read -r service port name <<< "$service_info"
    if sudo docker ps | grep -q "$service"; then
        echo "   ✅ $name: http://localhost:$port"
    else
        echo "   ❌ $name: http://localhost:$port (non déployé)"
    fi
done

echo ""
echo "📊 MONITORING:"
echo "   Health:   http://localhost:8081/actuator/health"
echo "   Metrics:  http://localhost:8081/actuator/metrics"
echo "   Logs:     sudo docker logs service-authentification -f"
