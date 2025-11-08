#!/bin/bash

echo "📦 INSTALLATION DES EXTENSIONS VS CODE RECOMMANDÉES"

echo ""
echo "Extensions Spring Boot:"
echo "======================="

# Liste des extensions à installer
EXTENSIONS=(
    "vmware.vscode-spring-boot"
    "vscjava.vscode-spring-initializr" 
    "vscjava.vscode-spring-boot-dashboard"
    "vscjava.vscode-java-pack"
    "pivotal.vscode-spring-boot"
    "redhat.java"
    "vscjava.vscode-java-debug"
    "vscjava.vscode-java-test"
    "vscjava.vscode-maven"
    "vscjava.vscode-java-dependency"
    "ms-vscode.vscode-docker"
)

for extension in "${EXTENSIONS[@]}"; do
    echo "🔧 Installation de: $extension"
    code --install-extension $extension
done

echo ""
echo "🎉 EXTENSIONS INSTALLÉES!"
echo ""
echo "💡 CONSEILS D'UTILISATION:"
echo "=========================="
echo "1. Spring Boot Dashboard: Affiche tous vos services en cours d'exécution"
echo "2. Spring Initializr: Créez de nouveaux services Spring Boot facilement"
echo "3. Java Debug: Déboguez vos services directement depuis VS Code"
echo "4. Docker: Gérez vos conteneurs Docker depuis VS Code"
echo "5. Maven: Exécutez les commandes Maven depuis l'explorateur"
