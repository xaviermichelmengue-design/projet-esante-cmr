#!/bin/bash

echo "🔧 Correction simple des services..."

# Arrêtez tous les services problématiques
docker rm -f esante-patient esante-consultation esante-laboratoire esante-facturation 2>/dev/null || true

# Service Authentification (doit marcher car c'est la base)
echo "🔄 Démarrage service-authentification..."
docker run -d --name esante-auth-fixed \
  -p 8090:8080 \
  -e SPRING_PROFILES_ACTIVE=docker \
  -e DB_URL=jdbc:postgresql://host.docker.internal:5432/esante_cmr \
  -e DB_USERNAME=postgres \
  -e DB_PASSWORD=password \
  esante-cmr/service-authentification:1.0.0

sleep 10

# Service Patient
echo "🔄 Démarrage service-patient..."
docker run -d --name esante-patient \
  -p 8091:8082 \
  -e SPRING_PROFILES_ACTIVE=docker \
  -e DB_URL=jdbc:postgresql://host.docker.internal:5432/esante_cmr \
  -e DB_USERNAME=postgres \
  -e DB_PASSWORD=password \
  -e AUTH_SERVICE_URL=http://host.docker.internal:8090 \
  esante-cmr/service-patient:1.0.0

sleep 10

# Test
echo "🧪 Test des services..."
curl -s http://localhost:8090/actuator/health >/dev/null && echo "✅ Authentification: http://localhost:8090" || echo "❌ Authentification"
curl -s http://localhost:8091/actuator/health >/dev/null && echo "✅ Patient: http://localhost:8091" || echo "❌ Patient"

echo "🎉 Correction terminée!"
