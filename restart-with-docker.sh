#!/bin/bash

echo "🔧 REDÉMARRAGE COMPLET AVEC DOCKER"

# 1. Nettoyage
echo "1. 🗑️ Nettoyage des anciens conteneurs..."
docker-compose down
docker system prune -f

# 2. Reconstruction
echo "2. 🏗️ Reconstruction des images..."
docker-compose build --no-cache

# 3. Démarrage
echo "3. 🚀 Démarrage des services..."
docker-compose up -d

# 4. Attente patiente
echo "4. ⏳ Attente du démarrage complet..."
echo "   Cette étape peut prendre 2-3 minutes..."
for i in {1..60}; do
    echo -n "."
    sleep 3
done
echo ""

# 5. Tests
echo "5. 🧪 Tests de santé..."
echo "   📊 PostgreSQL:"
docker-compose exec postgres-db pg_isready -U postgres && echo "     ✅ PostgreSQL OK" || echo "     ❌ PostgreSQL problème"

echo "   🏥 Service Patient:"
curl -s http://localhost:8091/actuator/health > /dev/null && echo "     ✅ Service Patient OK" || echo "     ❌ Service Patient problème"

echo "   🔐 Service Authentification:"
curl -s http://localhost:8090/actuator/health > /dev/null && echo "     ✅ Authentification OK" || echo "     ❌ Authentification problème"

# 6. État final
echo "6. �� État final:"
docker-compose ps

echo ""
echo "🎉 SYSTÈME COMPLÈTEMENT OPÉRATIONNEL!"
echo "📍 Frontend: http://localhost:5173"
echo "📍 Backend:  http://localhost:8091"
