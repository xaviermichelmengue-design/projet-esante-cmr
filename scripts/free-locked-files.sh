#!/bin/bash

echo "🔓 LIBÉRATION DES FICHIERS VERROUILLÉS PAR DOCKER"

echo "🛑 Arrêt de tous les conteneurs Docker..."
sudo docker stop $(sudo docker ps -aq) 2>/dev/null || true

echo "🧹 Nettoyage des conteneurs..."
sudo docker rm $(sudo docker ps -aq) 2>/dev/null || true

echo "�� Recherche des processus utilisant les fichiers JAR..."
for service in service-authentification service-patient service-consultation service-facturation service-laboratoire service-notification service-statistique; do
    echo "🔧 Vérification de $service..."
    
    # Trouver les processus utilisant les fichiers JAR
    JAR_FILE="$HOME/projet-esante-cmr/$service/target/*.jar"
    if ls $JAR_FILE > /dev/null 2>&1; then
        echo "📦 Fichier JAR trouvé pour $service"
        # Trouver les processus utilisant le fichier
        PIDS=$(sudo lsof +D ~/projet-esante-cmr/$service/target/ 2>/dev/null | grep java | awk '{print $2}' | uniq)
        if [ -n "$PIDS" ]; then
            echo "🔄 Arrêt des processus: $PIDS"
            sudo kill -9 $PIDS 2>/dev/null || true
        fi
    fi
done

echo "⏳ Attente de la libération des fichiers..."
sleep 3

echo "🧹 Nettoyage manuel des dossiers target..."
for service in service-authentification service-patient service-consultation service-facturation service-laboratoire service-notification service-statistique; do
    echo "🧹 Nettoyage de $service/target..."
    sudo rm -rf ~/projet-esante-cmr/$service/target/
    mkdir -p ~/projet-esante-cmr/$service/target/
    sudo chown -R $USER:$USER ~/projet-esante-cmr/$service/target/
done

echo "✅ Fichiers libérés et prêts pour la compilation!"
