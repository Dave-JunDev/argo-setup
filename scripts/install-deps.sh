#!/usr/bin/env bash

# Terminar el script inmediatamente si ocurre un error
set -euo pipefail

# Colores para la salida en terminal
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}=========================================${NC}"
echo -e "${BLUE}   Instalador de Dependencias de Lab K8s ${NC}"
echo -e "${BLUE}=========================================${NC}"

# 1. Verificar si Docker está instalado y corriendo
echo -e "\n${BLUE}[1/3] Verificando Docker...${NC}"
if ! command -v docker &> /dev/null; then
    echo -e "${YELLOW}❌ Docker no está instalado o no está en el PATH.${NC}"
    echo -e "Por favor, instala Docker primero para poder continuar."
    exit 1
fi

if ! docker info &> /dev/null; then
    echo -e "${YELLOW}❌ El servicio de Docker no está corriendo.${NC}"
    echo -e "Asegúrate de iniciar el demonio de Docker (ej. sudo systemctl start docker)."
    exit 1
fi
echo -e "${GREEN}✓ Docker está instalado y ejecutándose correctamente.${NC}"

# 2. Instalar o verificar kubectl
echo -e "\n${BLUE}[2/3] Verificando kubectl...${NC}"
if command -v kubectl &> /dev/null; then
    echo -e "${GREEN}✓ kubectl ya está instalado en: $(which kubectl)${NC}"
else
    echo -e "${YELLOW}➜ kubectl no encontrado. Instalando la última versión estable...${NC}"
    
    # Descargar el binario oficial
    curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
    
    # Dar permisos de ejecución e instalarlo en /usr/local/bin
    chmod +x kubectl
    sudo mv kubectl /usr/local/bin/kubectl
    
    echo -e "${GREEN}✓ kubectl instalado exitosamente.${NC}"
fi

# 3. Instalar o verificar k3d
echo -e "\n${BLUE}[3/3] Verificando k3d...${NC}"
if command -v k3d &> /dev/null; then
    echo -e "${GREEN}✓ k3d ya está instalado en: $(which k3d)${NC}"
else
    echo -e "${YELLOW}➜ k3d no encontrado. Instalando mediante el script oficial...${NC}"
    
    # Script oficial de instalación de k3d
    curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | TAG=v5.6.0 bash
    
    echo -e "${GREEN}✓ k3d instalado exitosamente.${NC}"
fi

echo -e "\n${GREEN}=========================================${NC}"
echo -e "${GREEN} 🎉 ¡Todas las dependencias están listas! ${NC}"
echo -e "${GREEN}=========================================${NC}"
echo -e "Próximo paso: Crear el script para levantar el clúster (k3d cluster create)."