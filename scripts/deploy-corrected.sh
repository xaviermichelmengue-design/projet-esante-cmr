#!/bin/bash

echo "🚀 Déploiement corrigé eSantéCmr..."

# 1. Vérifier l'infrastructure
echo "🔍 Vérification de l'infrastructure..."
cd ~/projet-esante-cmr/infrastructure/docker
sudo docker-compose ps

# 2. Construire le service Authentification avec Maven
echo "📦 Construction du service Authentification..."
cd ~/projet-esante-cmr/service-authentification
sudo mvn clean package -DskipTests
sudo docker build -t esante-cmr/authentification:1.0.0 .

# 3. Construire le service Patient
echo "📦 Construction du service Patient..."
cd ~/projet-esante-cmr/service-patient
sudo mvn clean package -DskipTests
sudo docker build -t esante-cmr/patient:1.0.0 .

# 4. Construire le service Consultation
echo "📦 Construction du service Consultation..."
cd ~/projet-esante-cmr/service-consultation
sudo mvn clean package -DskipTests
sudo docker build -t esante-cmr/consultation:1.0.0 .

# 5. Arrêter les anciens services
echo "🛑 Arrêt des anciens services..."
sudo docker stop service-auth service-patient service-consultation 2>/dev/null || true
sudo docker rm service-auth service-patient service-consultation 2>/dev/null || true

# 6. Démarrer les nouveaux services
echo "🚀 Démarrage des services..."

# Service Authentification
sudo docker run -d -p 8081:8081 --name service-auth --network docker_esante-network esante-cmr/authentification:1.0.0
echo "✅ Service Authentification démarré sur le port 8081"

# Attendre un peu
sleep 5

# Service Patient
sudo docker run -d -p 8082:8082 --name service-patient --network docker_esante-network esante-cmr/patient:1.0.0
echo "✅ Service Patient démarré sur le port 8082"

# Service Consultation
sudo docker run -d -p 8083:8083 --name service-consultation --network docker_esante-network esante-cmr/consultation:1.0.0
echo "✅ Service Consultation démarré sur le port 8083"

# 7. Vérification finale
echo "🔍 Vérification finale..."
sleep 10
sudo docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

echo ""
echo "🎉 Déploiement réussi!"
echo "🌐 Accès aux services:"
echo "   - 🔐 Authentification: http://localhost:8081"
echo "   - 🏥 Patient: http://localhost:8082" 
echo "   - 🩺 Consultation: http://localhost:8083"
echo "   - 🗄️  PostgreSQL: localhost:5433"
echo "   - 📊 MongoDB: localhost:27018"
echo "   - 📨 RabbitMQ: http://localhost:15673 (guest/guest)"
echo "   - 🔄 Redis: localhost:6380"
