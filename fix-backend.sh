#!/bin/bash

echo "🔧 RÉPARATION DU BACKEND eSantéCmr..."

cd ~/projet-esante-cmr

echo "1. 🛑 Arrêt des services..."
docker-compose down

echo "2. 🗑️ Nettoyage..."
docker system prune -f

echo "3. 🚀 Redémarrage des services..."
docker-compose up -d

echo "4. ⏳ Attente du démarrage..."
for i in {1..30}; do
    echo -n "."
    sleep 2
done
echo ""

echo "5. 🧪 Tests de santé..."
echo "   Service Patient:"
curl -s http://localhost:8091/actuator/health && echo " ✅" || echo " ❌"

echo "   Service Authentification:"
curl -s http://localhost:8090/actuator/health && echo " ✅" || echo " ❌"

echo "6. 📊 État final:"
docker-compose ps

echo ""
echo "🎉 Si les tests sont ✅, rafraîchissez votre navigateur sur http://localhost:5173"
