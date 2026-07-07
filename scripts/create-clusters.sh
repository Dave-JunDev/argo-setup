#!/usr/bin/env bash

set -euo pipefail

# Colores para la terminal
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}==================================================${NC}"
echo -e "${BLUE}   Creando Entorno Multi-Clúster (Mgmt & Apps)    ${NC}"
echo -e "${BLUE}==================================================${NC}"

# 1. Crear una red compartida de Docker si no existe para que los clústeres se comuniquen
if ! docker network inspect k3d-net &>/dev/null; then
    echo -e "\n${BLUE}[1/4] Creando red compartida de Docker 'k3d-net'...${NC}"
    docker network create k3d-net
else
    echo -e "\n${BLUE}[1/4] Red 'k3d-net' ya existe.${NC}"
fi

# 2. Crear el Clúster de Management (Donde vivirá Argo CD)
# Mapeamos el puerto 8080 para acceder al Dashboard de Argo CD en el host
echo -e "\n${BLUE}[2/4] Creando Clúster de Management (mgmt-cluster)...${NC}"
if ! k3d cluster list mgmt-cluster &>/dev/null; then
    k3d cluster create mgmt-cluster \
        --network k3d-net \
        --port "8080:80@loadbalancer" \
        --k3s-arg "--disable=traefik@server:0"
    echo -e "${GREEN}✓ Clúster 'mgmt-cluster' creado exitosamente.${NC}"
else
    echo -e "${YELLOW}⚠ El clúster 'mgmt-cluster' ya existe. Pasando de largo...${NC}"
fi

# 3. Crear el Clúster de Aplicaciones (Donde correrán las apps)
# Mapeamos el puerto 8081 para acceder a tus aplicaciones web locales
echo -e "\n${BLUE}[3/4] Creando Clúster de Aplicaciones (apps-cluster)...${NC}"
if ! k3d cluster list apps-cluster &>/dev/null; then
    k3d cluster create apps-cluster \
        --network k3d-net \
        --port "8081:80@loadbalancer"
    echo -e "${GREEN}✓ Clúster 'apps-cluster' creado exitosamente.${NC}"
else
    echo -e "${YELLOW}⚠ El clúster 'apps-cluster' ya existe. Pasando de largo...${NC}"
fi

# 4. Mostrar los contextos configurados en tu kubectl
echo -e "\n${BLUE}[4/4] Configurando contextos locales...${NC}"
echo -e "Para interactuar con el clúster de Management corre:"
echo -e "${GREEN}   kubectl config use-context k3d-mgmt-cluster${NC}"
echo -e "Para interactuar con el clúster de Aplicaciones corre:"
echo -e "${GREEN}   kubectl config use-context k3d-apps-cluster${NC}"

echo -e "\n${GREEN}==================================================${NC}"
echo -e "${GREEN} 🎉 ¡Clústeres creados y listos para GitOps!      ${NC}"
echo -e "${GREEN}==================================================${NC}"