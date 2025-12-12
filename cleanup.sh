#!/bin/bash

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

NAMESPACE="attractions"

echo -e "${YELLOW}=== Cleanup Kubernetes Resources ===${NC}"

read -p "This will delete all resources in namespace '${NAMESPACE}'. Continue? (y/N) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cancelled."
    exit 1
fi

echo -e "${YELLOW}Deleting namespace ${NAMESPACE}...${NC}"
kubectl delete namespace ${NAMESPACE} --ignore-not-found=true

echo -e "${YELLOW}Cleaning up Docker images...${NC}"
docker rmi attractions-api:latest attractions-frontend:latest 2>/dev/null || true

echo -e "${GREEN}Cleanup complete!${NC}"
