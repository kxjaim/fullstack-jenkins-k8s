#!/bin/bash
set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}=== Attractions K8s Deployment ===${NC}"

# Variables
NAMESPACE="attractions"
API_IMAGE="attractions-api"
FRONTEND_IMAGE="attractions-frontend"
API_HOST="${API_HOST:-http://192.168.20.53:30001}"

# Check if k3s is running
echo -e "${YELLOW}Checking k3s status...${NC}"
if ! kubectl get nodes > /dev/null 2>&1; then
    echo -e "${RED}Error: k3s is not running or kubectl is not configured${NC}"
    exit 1
fi
echo -e "${GREEN}k3s is running${NC}"

# Build Docker images
echo -e "${YELLOW}Building Docker images...${NC}"
docker build -t ${API_IMAGE}:latest ./01_api
docker build --build-arg API_HOST=${API_HOST} -t ${FRONTEND_IMAGE}:latest ./02_frontend
echo -e "${GREEN}Docker images built${NC}"

# Import images to k3s
echo -e "${YELLOW}Importing images to k3s...${NC}"
docker save ${API_IMAGE}:latest | sudo k3s ctr images import -
docker save ${FRONTEND_IMAGE}:latest | sudo k3s ctr images import -
echo -e "${GREEN}Images imported${NC}"

# Apply K8s manifests
echo -e "${YELLOW}Applying Kubernetes manifests...${NC}"
kubectl apply -k k8s/

# Wait for deployments
echo -e "${YELLOW}Waiting for deployments...${NC}"
kubectl rollout status deployment/mysql -n ${NAMESPACE} --timeout=120s
kubectl rollout status deployment/api -n ${NAMESPACE} --timeout=120s
kubectl rollout status deployment/frontend -n ${NAMESPACE} --timeout=120s

# Show status
echo -e "${GREEN}=== Deployment Complete ===${NC}"
echo ""
kubectl get pods -n ${NAMESPACE}
echo ""
kubectl get svc -n ${NAMESPACE}
echo ""
echo -e "${GREEN}Access your application:${NC}"
echo "  - Frontend:   http://<VPS_IP>:30000"
echo "  - API:        http://<VPS_IP>:30001"
echo "  - phpMyAdmin: http://<VPS_IP>:30888"
