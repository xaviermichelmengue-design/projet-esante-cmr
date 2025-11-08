#!/bin/bash

echo "🚀 REDÉPLOIEMENT AVEC CONFIGURATION CORRIGÉE"

# Vérifier le réseau
if ! sudo docker network ls | grep -q "esante-network"; then
    sudo docker network create esante-network
fi

# Services avec leurs ports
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
    
    # Arrêter l'ancien conteneur
    sudo docker stop $service 2>/dev/null || true
    sudo docker rm $service 2>/dev/null || true
    
    # Démarrer le nouveau
    if sudo docker run -d -p $port:$port --name $service --network esante-network esante-cmr/${service}:1.0.0; then
        echo "✅ $name - Démarré sur le port $port"
        return 0
    else
        echo "❌ $name - Erreur démarrage"
        return 1
    fi
}

# Déployer tous les services
for service_info in "${SERVICES[@]}"; do
    IFS=':' read -r service port name <<< "$service_info"
    deploy_service "$service" "$port" "$name"
    sleep 5  # Attendre plus longtemps entre les déploiements
done

echo ""
echo "⏳ Attente du démarrage et initialisation BDD (40 secondes)..."
sleep 40

echo ""
echo "🧪 TEST FINAL AVEC CONFIGURATION CORRIGÉE:"
echo "=========================================="

test_service_detailed() {
    local port=$1
    local name=$2
    
    echo ""
    echo "🔧 $name:"
    
    # Test health détaillé
    health_response=$(curl -s http://localhost:$port/actuator/health 2>/dev/null)
    if [ -n "$health_response" ]; then
        status=$(echo "$health_response" | grep -o '"status":"[^"]*"' | head -1)
        echo "   Health: $status"
        
        # Afficher les détails de santé
        db_status=$(echo "$health_response" | grep -o '"db":{"status":"[^"]*"' | head -1)
        if [ -n "$db_status" ]; then
            echo "   Database: $db_status"
        fi
    else
        echo "   Health: ❌ INDISPONIBLE"
    fi
    
    # Test API
    api_test=$(curl -s --connect-timeout 5 http://localhost:$port/api/test 2>/dev/null || echo "Service non accessible")
    echo "   API: $api_test"
    
    # Vérifier les logs récents pour erreurs
    echo "   Logs récents:"
    sudo docker logs $service --tail 3 2>/dev/null | grep -E "ERROR|Exception|Failed" | head -2 || echo "      Aucune erreur récente"
}

for service_info in "${SERVICES[@]}"; do
    IFS=':' read -r service port name <<< "$service_info"
    test_service_detailed "$port" "$name"
done

echo ""
echo "📊 RÉSUMÉ:"
echo "==========="
for service_info in "${SERVICES[@]}"; do
    IFS=':' read -r service port name <<< "$service_info"
    echo -n "   $name: "
    if curl -s http://localhost:$port/actuator/health > /dev/null; then
        status=$(curl -s http://localhost:$port/actuator/health | grep -o '"status":"[^"]*"' | head -1)
        echo "$status"
    else
        echo "❌ DOWN"
    fi
done

echo ""
echo "🎉 REDÉPLOIEMENT TERMINÉ!"
