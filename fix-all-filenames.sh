#!/bin/bash

echo "🔧 CORRECTION DES NOMS DE FICHIERS JAVA"

# Liste des services
services=("patient" "consultation" "facturation" "laboratoire" "notification" "statistique")

for service in "${services[@]}"; do
    service_dir="service-$service"
    echo "�� Correction de $service_dir..."
    
    if [ -d "$service_dir" ]; then
        cd "$service_dir"
        
        # Renommer le fichier d'application
        if [ -f "src/main/java/com/esante/cmr/$service/${service}Application.java" ]; then
            mv "src/main/java/com/esante/cmr/$service/${service}Application.java" \
               "src/main/java/com/esante/cmr/$service/${service^}Application.java"
            echo "✅ $service_dir - Fichier renommé"
        fi
        
        # Supprimer les fichiers en minuscules problématiques
        find src/main/java -name "*application.java" -type f -delete 2>/dev/null
        
        cd ..
    else
        echo "❌ $service_dir - Dossier non trouvé"
    fi
done

echo "🎉 Correction des noms terminée !"
