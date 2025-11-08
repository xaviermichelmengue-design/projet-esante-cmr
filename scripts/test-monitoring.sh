#!/bin/bash

echo "🧪 Test des endpoints de monitoring..."

echo ""
echo "🔍 Test des endpoints Health:"
echo "=============================="

check_health() {
    local service=$1
    local port=$2
    echo -n "   $service (:$port): "
    if curl -s http://localhost:$port/actuator/health | grep -q '"status":"UP"'; then
        echo "✅ UP"
    else
        echo "❌ DOWN"
    fi
}

check_health "Authentification" "8081"
check_health "Patient" "8082"
check_health "Consultation" "8083"

echo ""
echo "🔍 Test des endpoints Info:"
echo "============================"

check_info() {
    local service=$1
    local port=$2
    echo -n "   $service (:$port): "
    if curl -s http://localhost:$port/actuator/info | grep -q '"name"'; then
        echo "✅ OK"
    else
        echo "❌ Erreur"
    fi
}

check_info "Authentification" "8081"
check_info "Patient" "8082" 
check_info "Consultation" "8083"

echo ""
echo "🔍 Test des APIs:"
echo "=================="

check_api() {
    local service=$1
    local port=$2
    echo -n "   $service (:$port): "
    if curl -s http://localhost:$port/api/test | grep -q "fonctionne"; then
        echo "✅ OK"
    else
        echo "❌ Erreur"
    fi
}

check_api "Authentification" "8081"
check_api "Patient" "8082"
check_api "Consultation" "8083"

echo ""
echo "✅ Tests de monitoring terminés!"
