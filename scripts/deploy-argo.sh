#!/usr/bin/env bash

set -euo pipefail

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}==================================================${NC}"
echo -e "${BLUE}       Instalando Argo CD en clúster Mgmt         ${NC}"
echo -e "${BLUE}==================================================${NC}"

# 1. Asegurar contexto correcto
echo -e "\n${BLUE}[1/6] Cambiando contexto a k3d-mgmt-cluster...${NC}"
kubectl config use-context k3d-mgmt-cluster

# 2. Crear el namespace si no existe
echo -e "\n${BLUE}[2/6] Creando namespace 'argocd'...${NC}"
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -

# 3. Aplicar manifiestos oficiales de Argo CD con Server-Side Apply
echo -e "\n${BLUE}[3/6] Aplicando manifiestos oficiales de Argo CD...${NC}"
kubectl apply --server-side --force-conflicts -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# 4. Cambiar el tipo de servicio a LoadBalancer para exponerlo mediante k3d
echo -e "\n${BLUE}[4/6] Configurando servicio como LoadBalancer...${NC}"
kubectl patch svc argocd-server -n argocd -p '{"spec": {"type": "LoadBalancer"}}'

# 5. Forzar modo HTTP no seguro para compatibilidad con el puerto 80 del LoadBalancer
echo -e "\n${BLUE}[5/6] Configurando modo HTTP local (ARGOCD_SERVER_INSECURE)...${NC}"
kubectl set env deployment/argocd-server -n argocd ARGOCD_SERVER_INSECURE=true

# 6. Esperar a que los pods se estabilicen con la nueva configuración
echo -e "\n${BLUE}[6/6] Esperando a que el pod de Argo CD esté listo...${NC}"
kubectl wait --namespace argocd \
  --for=condition=ready pod \
  --selector=app.kubernetes.io/name=argocd-server \
  --timeout=120s

# Extraer contraseña inicial
ARGOCD_PASSWORD=$(kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d)

echo -e "\n${GREEN}==================================================${NC}"
echo -e "${GREEN} 🎉 ¡Argo CD ha sido desplegado exitosamente!     ${NC}"
echo -e "${GREEN}==================================================${NC}"
echo -e "\n${BLUE}🖥️  Acceso a la Interfaz Web (No requiere port-forward):${NC}"
echo -e "   👉 Abre en tu navegador: ${GREEN}http://localhost:8080${NC}"
echo -e "\n${BLUE}🔐 Credenciales de Acceso:${NC}"
echo -e "   👤 Usuario:  ${GREEN}admin${NC}"
echo -e "   🔑 Password: ${GREEN}${ARGOCD_PASSWORD}${NC}"
echo -e "=================================================="