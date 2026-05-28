#!/bin/bash

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}   Desplegando Notification Service${NC}"
echo -e "${GREEN}========================================${NC}"

# Obtener ruta absoluta
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# 1. Construir layer
echo -e "${YELLOW}🔧 Construyendo layer...${NC}"
./build-layer.sh
if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Error construyendo layer${NC}"
    exit 1
fi

# 2. Empaquetar lambdas
echo -e "${YELLOW}📦 Empaquetando lambdas...${NC}"
./package-lambdas.sh
if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Error empaquetando lambdas${NC}"
    exit 1
fi

# 3. Subir plantillas a S3 (solo si el bucket ya existe)
echo -e "${YELLOW}📤 Subiendo plantillas a S3...${NC}"
if [ -f "./upload-templates.sh" ]; then
    chmod +x upload-templates.sh
    ./upload-templates.sh
else
    echo -e "${YELLOW}   ⚠️ upload-templates.sh no encontrado, omitiendo${NC}"
fi

# 4. Ir a Terraform y desplegar
echo -e "${YELLOW}🏗️ Desplegando con Terraform...${NC}"
cd terraform
terraform init
terraform plan
terraform apply -auto-approve

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}✅ Notification Service desplegado${NC}"
echo -e "${GREEN}========================================${NC}"