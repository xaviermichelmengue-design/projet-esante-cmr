#!/bin/bash

echo "🏗️ CRÉATION DE TOUS LES SERVICES MANQUANTS"

create_service() {
    local service_name=$1
    local port=$2
    local description=$3
    
    echo ""
    echo "🔧 Création de $service_name (port $port)..."
    
    cd ~/projet-esante-cmr
    
    # Créer le dossier du service
    rm -rf $service_name
    mkdir -p $service_name
    cd $service_name
    
    # Créer la structure Maven
    cat > pom.xml << POMEOF
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0" 
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 
         https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.1.0</version>
        <relativePath/>
    </parent>
    <groupId>com.esante.cmr</groupId>
    <artifactId>$service_name</artifactId>
    <version>0.0.1-SNAPSHOT</version>
    <name>$service_name</name>
    <description>$description</description>
    <properties>
        <java.version>17</java.version>
    </properties>
    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-actuator</artifactId>
        </dependency>
POMEOF

    # Ajouter les dépendances spécifiques
    case $service_name in
        "service-facturation"|"service-laboratoire")
            cat >> pom.xml << DEPEOF
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-jpa</artifactId>
        </dependency>
        <dependency>
            <groupId>org.postgresql</groupId>
            <artifactId>postgresql</artifactId>
            <scope>runtime</scope>
        </dependency>
DEPEOF
            ;;
        "service-statistique")
            cat >> pom.xml << DEPEOF
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-mongodb</artifactId>
        </dependency>
DEPEOF
            ;;
    esac

    # Fin du pom.xml
    cat >> pom.xml << ENDPOM
    </dependencies>

    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
            </plugin>
        </plugins>
    </build>
</project>
ENDPOM

    # Créer la structure des dossiers
    mkdir -p src/main/java/com/esante/cmr/${service_name#service-}
    mkdir -p src/main/resources

    # Classe principale
    cat > src/main/java/com/esante/cmr/${service_name#service-}/${service_name^}.java << APPEOF
package com.esante.cmr.${service_name#service-};

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class ${service_name^} {
    public static void main(String[] args) {
        SpringApplication.run(${service_name^}.class, args);
    }
}
APPEOF

    # Créer le contrôleur
    mkdir -p src/main/java/com/esante/cmr/${service_name#service-}/controller
    
    cat > src/main/java/com/esante/cmr/${service_name#service-}/controller/${service_name^}Controller.java << CONTROLLEREOF
package com.esante.cmr.${service_name#service-}.controller;

import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api")
public class ${service_name^}Controller {
    
    @GetMapping("/status")
    public Map<String, String> getStatus() {
        return Map.of(
            "service", "${service_name#service-}",
            "status", "OK",
            "port", "$port",
            "message", "$description"
        );
    }
    
    @GetMapping("/test")
    public String test() {
        return "Service ${service_name#service-} fonctionne sur le port $port!";
    }
}
CONTROLLEREOF

    # Configuration
    cat > src/main/resources/application.properties << PROPSEOF
server.port=$port

# Configuration Actuator
management.endpoints.web.exposure.include=health,info,metrics
management.endpoint.health.show-details=always

# Configuration base de données
PROPSEOF

    # Configuration DB spécifique
    case $service_name in
        "service-facturation"|"service-laboratoire")
            cat >> src/main/resources/application.properties << DBPROPS
spring.datasource.url=jdbc:postgresql://localhost:5433/esante_cmr
spring.datasource.username=esante_user
spring.datasource.password=esante_password
spring.jpa.hibernate.ddl-auto=update
spring.jpa.show-sql=true
DBPROPS
            ;;
        "service-statistique")
            cat >> src/main/resources/application.properties << DBPROPS
spring.data.mongodb.uri=mongodb://admin:mongopassword@localhost:27018/esante_cmr?authSource=admin
DBPROPS
            ;;
    esac

    # Fin de la configuration
    cat >> src/main/resources/application.properties << ENDPROPS

# Logging
logging.level.com.esante.cmr=INFO

# Info endpoint
info.app.name=eSantéCmr - Service ${service_name#service-}
info.app.version=1.0.0
info.app.description=$description
ENDPROPS

    # Dockerfile
    cat > Dockerfile << DOCKEREOF
FROM alpine:latest
RUN apk add --no-cache openjdk17-jre
WORKDIR /app
COPY target/*.jar app.jar
EXPOSE $port
ENTRYPOINT ["java", "-jar", "app.jar"]
DOCKEREOF

    echo "✅ $service_name créé avec succès!"
}

# Créer tous les services manquants
create_service "service-facturation" "8084" "Microservice de gestion des factures et paiements"
create_service "service-laboratoire" "8085" "Microservice de gestion des analyses de laboratoire" 
create_service "service-notification" "8086" "Microservice d'envoi de notifications (SMS, Email)"
create_service "service-statistique" "8087" "Microservice d'analyse et de statistiques médicales"

echo ""
echo "🎯 COMPILATION DES SERVICES..."
cd ~/projet-esante-cmr

for service in service-facturation service-laboratoire service-notification service-statistique; do
    echo ""
    echo "🔨 Compilation de $service..."
    cd $service
    if sudo mvn clean compile -DskipTests; then
        echo "✅ $service - Compilation réussie"
        
        # Packaging
        if sudo mvn package -DskipTests; then
            echo "✅ $service - Packaging réussi"
        else
            echo "❌ $service - Échec packaging"
        fi
    else
        echo "❌ $service - Échec compilation"
    fi
    cd ..
done

echo ""
echo "�� CONSTRUCTION DES IMAGES DOCKER..."
for service in service-facturation service-laboratoire service-notification service-statistique; do
    echo ""
    echo "🐳 Construction de $service..."
    cd $service
    if sudo docker build -t esante-cmr/${service}:1.0.0 .; then
        echo "✅ $service - Image Docker créée"
    else
        echo "❌ $service - Échec construction Docker"
    fi
    cd ..
done

echo ""
echo "🎉 CRÉATION TERMINÉE!"
echo "📊 SERVICES CRÉÉS:"
echo "   🔧 Facturation:   http://localhost:8084"
echo "   🔬 Laboratoire:   http://localhost:8085" 
echo "   📢 Notification:  http://localhost:8086"
echo "   📈 Statistique:   http://localhost:8087"
