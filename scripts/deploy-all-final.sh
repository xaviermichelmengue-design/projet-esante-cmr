#!/bin/bash

echo "🚀 DÉPLOIEMENT COMPLET FINAL eSantéCmr"

# Vérifier et créer le réseau
if ! sudo docker network ls | grep -q "esante-network"; then
    echo "🌐 Création du réseau esante-network..."
    sudo docker network create esante-network
fi

echo "✅ Réseau Docker prêt"

# Liste de tous les services avec leurs ports
SERVICES=(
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
    echo "🔧 Déploiement de $name..."
    
    # Vérifier que l'image existe
    if ! sudo docker images | grep -q "esante-cmr/$service"; then
        echo "❌ Image manquante pour $name"
        return 1
    fi
    
    # Arrêter l'ancien conteneur
    echo "   🛑 Arrêt de l'ancien conteneur..."
    sudo docker stop $service 2>/dev/null || true
    sudo docker rm $service 2>/dev/null || true
    
    # Démarrer le nouveau conteneur
    echo "   🚀 Démarrage sur le port $port..."
    if sudo docker run -d -p $port:$port --name $service --network esante-network esante-cmr/${service}:1.0.0; then
        echo "✅ $name - Démarré avec succès"
        return 0
    else
        echo "❌ $name - Erreur lors du démarrage"
        return 1
    fi
}

echo ""
echo "📦 DÉPLOIEMENT DES 7 SERVICES..."
echo "================================"

# Déployer tous les services
for service_info in "${SERVICES[@]}"; do
    IFS=':' read -r service port name <<< "$service_info"
    deploy_service "$service" "$port" "$name"
    sleep 3
done

echo ""
echo "⏳ Attente du démarrage complet (30 secondes)..."
sleep 30

echo ""
echo "📊 ÉTAT FINAL DES CONTENEURS:"
echo "=============================="
sudo docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

echo ""
echo "🧪 TEST COMPLET DES SERVICES:"
echo "=============================="

test_service() {
    local port=$1
    local name=$2
    
    echo ""
    echo "🔧 $name:"
    echo -n "   Health: "
    if curl -s --connect-timeout 5 http://localhost:$port/actuator/health > /dev/null; then
        echo "✅ UP"
        # Afficher le statut détaillé
        status=$(curl -s http://localhost:$port/actuator/health 2>/dev/null | grep -o '"status":"[^"]*"' | head -1 || echo '"status":"UNKNOWN"')
        echo "   $status"
    else
        echo "❌ DOWN"
    fi
    
    echo -n "   API Test: "
    api_test=$(curl -s --connect-timeout 3 http://localhost:$port/api/test 2>/dev/null || echo "Service non accessible")
    echo "📡 $api_test"
    
    echo -n "   Info: "
    info=$(curl -s --connect-timeout 3 http://localhost:$port/actuator/info 2>/dev/null)
    if echo "$info" | grep -q '"name"'; then
        echo "✅ Disponible"
    else
        echo "❌ Indisponible"
    fi
}

# Tester tous les services
for service_info in "${SERVICES[@]}"; do
    IFS=':' read -r service port name <<< "$service_info"
    test_service "$port" "$name"
done

echo ""
echo "🎉 DÉPLOIEMENT TERMINÉ AVEC SUCCÈS!"
echo ""
echo "🌐 ARCHITECTURE MICROSERVICES eSantéCmr:"
echo "========================================"
echo "   🔐 Authentification: http://localhost:8081"
echo "   🏥 Patient:          http://localhost:8082" 
echo "   🩺 Consultation:     http://localhost:8083"
echo "   💰 Facturation:      http://localhost:8084"
echo "   🔬 Laboratoire:      http://localhost:8085"
echo "   📧 Notification:     http://localhost:8086"
echo "   📊 Statistique:      http://localhost:8087"
echo ""
echo "�� ENDPOINTS DE MONITORING:"
echo "==========================="
echo "   Health:   http://localhost:8081/actuator/health"
echo "   Info:     http://localhost:8081/actuator/info"
echo "   Metrics:  http://localhost:8081/actuator/metrics"
echo ""
echo "🐳 COMMANDES DOCKER UTILES:"
echo "==========================="
echo "   Voir les logs:    sudo docker logs service-authentification -f"
echo "   Shell dans cont.: sudo docker exec -it service-authentification sh"
echo "   Redémarrer:       sudo docker restart service-authentification"
echo "   Arrêter tout:     sudo docker stop \$(sudo docker ps -aq)"
echo "   Voir stats:       sudo docker stats"
echo ""
echo "🔧 POUR DÉVELOPPEMENT:"
echo "======================"
echo "   Les services communiquent via le réseau: esante-network"
echo "   Base de données: PostgreSQL sur localhost:5433"
echo "   Message broker: RabbitMQ sur localhost:15673"
echo "   Cache: Redis sur localhost:6380"
