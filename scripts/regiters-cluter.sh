#!/usr/bin/env bash

set -euo pipefail

GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}==================================================${NC}"
echo -e "${BLUE}   Registrando apps-cluster en Argo CD (Mgmt)     ${NC}"
echo -e "${BLUE}==================================================${NC}"

echo -e "\n${BLUE}[1/2] Aplicando permisos en apps-cluster...${NC}"
# Crear o actualizar componentes de acceso en el clúster de aplicaciones
kubectl apply --context k3d-apps-cluster -f - <<EOF
apiVersion: v1
kind: ServiceAccount
metadata:
  name: argocd-manager
  namespace: kube-system
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: argocd-manager-role
rules:
- apiGroups: ["*"]
  resources: ["*"]
  verbs: ["*"]
- nonResourceURLs: ["*"]
  verbs: ["*"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: argocd-manager-role-binding
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: argocd-manager-role
subjects:
- kind: ServiceAccount
  name: argocd-manager
  namespace: kube-system
EOF

echo -e "\n${BLUE}[2/2] Creando secreto de conexión en clúster Management...${NC}"
# Registrar el clúster de aplicaciones dentro del ecosistema de Argo CD usando la red interna de Docker
kubectl apply --context k3d-mgmt-cluster -f - <<EOF
apiVersion: v1
kind: Secret
metadata:
  name: apps-cluster-secret
  namespace: argocd
  labels:
    argocd.argoproj.io/secret-type: cluster
type: Opaque
stringData:
  name: apps-cluster
  server: https://k3d-apps-cluster-server-0:6443
  config: |
    {
      "tlsClientConfig": {
        "insecure": true
      }
    }
EOF

echo -e "\n${GREEN}==================================================${NC}"
echo -e "${GREEN} 🎉 ¡Clúster 'apps-cluster' registrado con éxito! ${NC}"
echo -e "${GREEN}==================================================${NC}"