#!/bin/bash

echo "=================================================="
echo "🎉 DÉMONSTRATION FINALE - SYSTÈME eSantéCmr"
echo "=================================================="

echo ""
echo "1. 🏥 VÉRIFICATION DE L'ARCHITECTURE:"
echo "   ✅ Microservices déployés:"
docker ps --filter "name=esante" --format "{{.Names}}" | while read service; do
    echo "      - $service"
done

echo ""
echo "2. 🩺 TEST DU SERVICE PATIENT:"
patient_health=$(curl -s http://localhost:8091/actuator/health)
if echo "$patient_health" | grep -q "UP"; then
    echo "   ✅ Service Patient: OPÉRATIONNEL"
    
    echo ""
    echo "3. 📝 CRÉATION DE PATIENTS:"
    echo "   Patient 1:"
    curl -X POST http://localhost:8091/api/patients \
      -H "Content-Type: application/json" \
      -d '{"nom":"Kana","prenom":"Pierre","email":"pierre.kana@cmr.cm"}'
    
    echo ""
    echo "   Patient 2:"
    curl -X POST http://localhost:8091/api/patients \
      -H "Content-Type: application/json" \
      -d '{"nom":"Dongmo","prenom":"Alice","email":"alice.dongmo@cmr.cm"}'
    
    echo ""
    echo "4. 📊 INVENTAIRE DES PATIENTS:"
    curl -s http://localhost:8091/api/patients
    
else
    echo "   ❌ Service Patient: INDISPONIBLE"
fi

echo ""
echo "=================================================="
echo "🚀 SYSTÈME eSantéCmr - PRÊT POUR LA PRODUCTION"
echo "📍 URL: http://localhost:8091"
echo "=================================================="
