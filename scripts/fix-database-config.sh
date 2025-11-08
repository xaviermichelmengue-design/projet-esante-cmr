#!/bin/bash

echo "🔧 CORRECTION DES CONFIGURATIONS BASE DE DONNÉES"

# Arrêter tous les services
echo "🛑 Arrêt des services..."
sudo docker stop $(sudo docker ps -aq) 2>/dev/null || true

# Mettre à jour les configurations pour utiliser le nom du conteneur PostgreSQL
update_config() {
    local service=$1
    local port=$2
    
    echo ""
    echo "🔧 Mise à jour de $service..."
    cd ~/projet-esante-cmr/$service/src/main/resources
    
    # Créer une configuration corrigée
    cat > application.properties << PROPERTIES
server.port=$port

# Configuration Actuator
management.endpoints.web.exposure.include=health,info,metrics,env
management.endpoint.health.show-details=always
management.endpoint.health.show-components=always

# Configuration PostgreSQL - Utilisation du nom du conteneur
spring.datasource.url=jdbc:postgresql://esante-postgres:5432/esante_cmr
spring.datasource.username=esante_user
spring.datasource.password=esante_password

# Configuration JPA
spring.jpa.hibernate.ddl-auto=update
spring.jpa.show-sql=true
spring.jpa.properties.hibernate.dialect=org.hibernate.dialect.PostgreSQLDialect

# Logging
logging.level.com.esante.cmr=INFO
logging.level.org.springframework.boot.actuate=INFO

# Info endpoint
info.app.name=eSantéCmr - $service
info.app.version=1.0.0
info.app.description=Microservice $service du système eSantéCmr
PROPERTIES

    echo "✅ Configuration mise à jour pour $service"
}

# Mettre à jour tous les services
update_config "service-authentification" "8081"
update_config "service-patient" "8082"
update_config "service-consultation" "8083"
update_config "service-facturation" "8084"
update_config "service-laboratoire" "8085"
update_config "service-notification" "8086"
update_config "service-statistique" "8087"

echo ""
echo "🏗️ Reconstruction des images avec la configuration corrigée..."

rebuild_service() {
    local service=$1
    local port=$2
    local name=$3
    
    echo ""
    echo "🔨 Reconstruction de $name..."
    cd ~/projet-esante-cmr/$service
    
    # Recompiler avec la nouvelle configuration
    sudo mvn clean package -DskipTests
    
    # Reconstruire l'image Docker
    sudo docker build -t esante-cmr/${service}:1.0.0 .
    
    echo "✅ $name - Reconstruit"
}

# Reconstruire les services
rebuild_service "service-authentification" "8081" "Authentification"
rebuild_service "service-patient" "8082" "Patient"
rebuild_service "service-consultation" "8083" "Consultation"
rebuild_service "service-facturation" "8084" "Facturation" 
rebuild_service "service-laboratoire" "8085" "Laboratoire"
rebuild_service "service-notification" "8086" "Notification"
rebuild_service "service-statistique" "8087" "Statistique"

echo ""
echo "🎉 RECONSTRUCTION TERMINÉE!"
echo "Les services utilisent maintenant esante-postgres:5432 au lieu de localhost:5433"
