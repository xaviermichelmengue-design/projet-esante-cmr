#!/bin/bash

echo "🎯 CONFIGURATION VS CODE AVANCÉE POUR TOUS LES SERVICES"

SERVICES=(
    "service-authentification:8081:Authentification"
    "service-patient:8082:Patient"
    "service-consultation:8083:Consultation"
    "service-facturation:8084:Facturation"
    "service-laboratoire:8085:Laboratoire"
    "service-notification:8086:Notification"
    "service-statistique:8087:Statistique"
)

# Mettre à jour la configuration workspace principale
echo "🔧 Mise à jour du workspace principal..."
cat > ~/projet-esante-cmr/esante-cmr.code-workspace << WORKSPACEEOF
{
  "folders": [
    {
      "name": "📁 Racine Projet eSantéCmr",
      "path": "."
    },
    {
      "name": "🔐 Service Authentification",
      "path": "./service-authentification"
    },
    {
      "name": "🏥 Service Patient",
      "path": "./service-patient"
    },
    {
      "name": "🩺 Service Consultation", 
      "path": "./service-consultation"
    },
    {
      "name": "💰 Service Facturation",
      "path": "./service-facturation"
    },
    {
      "name": "🔬 Service Laboratoire",
      "path": "./service-laboratoire"
    },
    {
      "name": "📧 Service Notification",
      "path": "./service-notification"
    },
    {
      "name": "📊 Service Statistique",
      "path": "./service-statistique"
    },
    {
      "name": "�� Scripts et Utilitaires",
      "path": "./scripts"
    },
    {
      "name": "🐳 Infrastructure Docker",
      "path": "./infrastructure"
    }
  ],
  "settings": {
    "java.compile.nullAnalysis.mode": "automatic",
    "java.configuration.updateBuildConfiguration": "automatic",
    "java.dependency.packagePresentation": "hierarchical",
    "java.dependency.syncWithFolderExplorer": true,
    "spring-boot.dashboards.enableNativeSupport": true,
    "java.configuration.runtimes": [
      {
        "name": "JavaSE-17",
        "path": "/usr/lib/jvm/java-17-openjdk-amd64",
        "default": true
      }
    ]
  },
  "extensions": {
    "recommendations": [
      "vmware.vscode-spring-boot",
      "vscjava.vscode-spring-initializr",
      "vscjava.vscode-spring-boot-dashboard",
      "vscjava.vscode-java-pack",
      "pivotal.vscode-spring-boot",
      "redhat.java",
      "vscjava.vscode-java-debug",
      "vscjava.vscode-java-test",
      "vscjava.vscode-maven",
      "vscjava.vscode-java-dependency",
      "ms-vscode.vscode-docker",
      "ms-azuretools.vscode-docker"
    ]
  }
}
WORKSPACEEOF

# Configuration pour chaque service
for service_info in "${SERVICES[@]}"; do
    IFS=':' read -r service port name <<< "$service_info"
    
    echo ""
    echo "🔧 Configuration avancée de $name..."
    
    cd ~/projet-esante-cmr/$service
    
    # Créer la configuration .vscode avancée
    mkdir -p .vscode
    
    cat > .vscode/settings.json << SETTINGSEOF
{
  "java.configuration.updateBuildConfiguration": "automatic",
  "java.compile.nullAnalysis.mode": "automatic",
  "java.configuration.maven.userSettings": "/home/michel/.m2/settings.xml",
  "spring-boot.dashboards": [
    {
      "name": "eSantéCmr - $name",
      "projectName": "$service",
      "port": $port
    }
  ],
  "java.project.sourcePaths": [
    "src/main/java",
    "src/test/java"
  ],
  "java.project.outputPath": "target/classes",
  "java.project.referencedLibraries": [
    "target/**/*.jar"
  ]
}
SETTINGSEOF

    # Créer les tâches VS Code
    cat > .vscode/tasks.json << TASKSEOF
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "Build $name",
      "type": "shell",
      "command": "mvn",
      "args": [
        "clean",
        "compile",
        "-DskipTests"
      ],
      "group": "build",
      "presentation": {
        "echo": true,
        "reveal": "always",
        "focus": false,
        "panel": "shared"
      },
      "problemMatcher": []
    },
    {
      "label": "Run $name",
      "type": "shell", 
      "command": "mvn",
      "args": [
        "spring-boot:run",
        "-Dspring-boot.run.jvmArguments=-Xdebug -Xrunjdwp:transport=dt_socket,server=y,suspend=n,address=5005"
      ],
      "group": "build",
      "presentation": {
        "echo": true,
        "reveal": "always",
        "focus": false,
        "panel": "shared"
      },
      "problemMatcher": []
    }
  ]
}
TASKSEOF

    # Créer le fichier .classpath pour une meilleure détection Eclipse
    cat > .classpath << CLASSPATHEOF
<?xml version="1.0" encoding="UTF-8"?>
<classpath>
  <classpathentry kind="src" output="target/classes" path="src/main/java">
    <attributes>
      <attribute name="optional" value="true"/>
      <attribute name="maven.pomderived" value="true"/>
    </attributes>
  </classpathentry>
  <classpathentry kind="src" output="target/test-classes" path="src/test/java">
    <attributes>
      <attribute name="optional" value="true"/>
      <attribute name="maven.pomderived" value="true"/>
      <attribute name="test" value="true"/>
    </attributes>
  </classpathentry>
  <classpathentry kind="con" path="org.eclipse.jdt.launching.JRE_CONTAINER/org.eclipse.jdt.internal.debug.ui.launcher.StandardVMType/JavaSE-17">
    <attributes>
      <attribute name="maven.pomderived" value="true"/>
    </attributes>
  </classpathentry>
  <classpathentry kind="con" path="org.eclipse.m2e.MAVEN2_CLASSPATH_CONTAINER">
    <attributes>
      <attribute name="maven.pomderived" value="true"/>
    </attributes>
  </classpathentry>
  <classpathentry kind="output" path="target/classes"/>
</classpath>
CLASSPATHEOF

    echo "✅ $name - Configuration VS Code avancée appliquée"
done

echo ""
echo "🎯 CONFIGURATION DES PROFILS DE LANCEMENT:"
echo "=========================================="

# Mettre à jour le fichier launch.json principal
mkdir -p ~/projet-esante-cmr/.vscode

cat > ~/projet-esante-cmr/.vscode/launch.json << LAUNCHEOF
{
  "version": "0.2.0",
  "configurations": [
    {
      "type": "java",
      "name": "Debug Authentification",
      "request": "launch",
      "mainClass": "com.esante.cmr.authentification.AuthentificationApplication",
      "projectName": "service-authentification",
      "args": "--server.port=8081"
    },
    {
      "type": "java",
      "name": "Debug Patient",
      "request": "launch",
      "mainClass": "com.esante.cmr.patient.PatientApplication",
      "projectName": "service-patient", 
      "args": "--server.port=8082"
    },
    {
      "type": "java",
      "name": "Debug Consultation",
      "request": "launch",
      "mainClass": "com.esante.cmr.consultation.ConsultationApplication",
      "projectName": "service-consultation",
      "args": "--server.port=8083"
    },
    {
      "type": "java",
      "name": "Debug Facturation",
      "request": "launch",
      "mainClass": "com.esante.cmr.facturation.FacturationApplication",
      "projectName": "service-facturation",
      "args": "--server.port=8084"
    },
    {
      "type": "java",
      "name": "Debug Laboratoire",
      "request": "launch", 
      "mainClass": "com.esante.cmr.laboratoire.LaboratoireApplication",
      "projectName": "service-laboratoire",
      "args": "--server.port=8085"
    },
    {
      "type": "java",
      "name": "Debug Notification",
      "request": "launch",
      "mainClass": "com.esante.cmr.notification.NotificationApplication",
      "projectName": "service-notification",
      "args": "--server.port=8086"
    },
    {
      "type": "java",
      "name": "Debug Statistique",
      "request": "launch",
      "mainClass": "com.esante.cmr.statistique.StatistiqueApplication", 
      "projectName": "service-statistique",
      "args": "--server.port=8087"
    },
    {
      "type": "java",
      "name": "Debug Current File",
      "request": "launch",
      "mainClass": "\${file}"
    }
  ]
}
LAUNCHEOF

echo ""
echo "🎉 CONFIGURATION VS CODE AVANCÉE TERMINÉE!"
echo ""
echo "📋 INSTRUCTIONS FINALES:"
echo "========================"
echo "1. Fermez VS Code complètement"
echo "2. Rouvrez le workspace: esante-cmr.code-workspace"
echo "3. Attendez que Maven importe tous les projets"
echo "4. Ouvrez Spring Boot Dashboard (Ctrl+Shift+P)"
echo "5. Vous devriez voir TOUS les 7 services!"
