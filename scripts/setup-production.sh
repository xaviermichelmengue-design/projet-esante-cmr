#!/bin/bash

echo "🏗️ CONFIGURATION PRODUCTION eSantéCmr"

echo ""
echo "1. Orchestration Kubernetes:"
mkdir -p ~/projet-esante-cmr/kubernetes

cat > ~/projet-esante-cmr/kubernetes/deployment.yml << K8SEOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: esante-authentification
spec:
  replicas: 3
  selector:
    matchLabels:
      app: authentification
  template:
    metadata:
      labels:
        app: authentification
    spec:
      containers:
      - name: authentification
        image: esante-cmr/service-authentification:1.0.0
        ports:
        - containerPort: 8081
        env:
        - name: SPRING_PROFILES_ACTIVE
          value: "production"
---
apiVersion: v1
kind: Service
metadata:
  name: authentification-service
spec:
  selector:
    app: authentification
  ports:
  - protocol: TCP
    port: 8081
    targetPort: 8081
K8SEOF

echo ""
echo "2. Base de données production:"
echo "   - PostgreSQL avec réplication"
echo "   - Sauvegardes automatiques"
echo "   - Monitoring des performances"

echo ""
echo "3. Sécurité production:"
echo "   - Certificats SSL valides"
echo "   - WAF (Web Application Firewall)"
echo "   - DDoS protection"

echo ""
echo "4. Monitoring et logs:"
echo "   - Prometheus + Grafana"
echo "   - ELK Stack (Elasticsearch, Logstash, Kibana)"
echo "   - Alerting"

echo ""
echo "5. CI/CD:"
echo "   - Pipeline Jenkins/GitLab CI"
echo "   - Tests automatisés"
echo "   - Déploiement blue-green"
