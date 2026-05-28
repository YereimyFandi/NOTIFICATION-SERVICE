#!/bin/bash

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}📦 Empaquetando lambdas de notification-service${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"

# Obtener la ruta absoluta del script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NOTIFICATION_SERVICE_DIR="$SCRIPT_DIR"
LAMBDAS_DIR="$NOTIFICATION_SERVICE_DIR/lambdas"

echo -e "${YELLOW}📂 Directorio base: $NOTIFICATION_SERVICE_DIR${NC}"
echo -e "${YELLOW}📂 Lambdas dir: $LAMBDAS_DIR${NC}"

# Verificar que la carpeta lambdas existe
if [ ! -d "$LAMBDAS_DIR" ]; then
    echo -e "${RED}❌ Error: No existe el directorio $LAMBDAS_DIR${NC}"
    exit 1
fi

# Verificar que node y npm están instalados
if ! command -v node &> /dev/null; then
    echo -e "${RED}❌ Error: Node.js no está instalado${NC}"
    echo -e "${YELLOW}   Instálalo con: sudo apt update && sudo apt install nodejs npm${NC}"
    exit 1
fi

NODE_VERSION=$(node -v)
echo -e "${GREEN}✅ Node.js detectado: $NODE_VERSION${NC}"

# Array de lambdas
lambdas=(
    "send-notifications"
    "send-notifications-error"
)

# Limpiar zips anteriores
echo -e "${YELLOW}🧹 Limpiando zips anteriores...${NC}"
rm -f "$LAMBDAS_DIR"/*.zip

# Contador para progreso
total=${#lambdas[@]}
current=0

# Empaquetar cada lambda
for lambda in "${lambdas[@]}"; do
    current=$((current + 1))
    echo -e "${BLUE}────────────────────────────────────────────────────────${NC}"
    echo -e "${YELLOW}[$current/$total] Empaquetando: ${GREEN}$lambda${NC}"
    
    LAMBDA_DIR="$LAMBDAS_DIR/$lambda"
    
    # Verificar que la carpeta existe
    if [ ! -d "$LAMBDA_DIR" ]; then
        echo -e "${RED}   ❌ Error: No existe $LAMBDA_DIR${NC}"
        continue
    fi
    
    cd "$LAMBDA_DIR"
    
    # Instalar dependencias si existe package.json
    if [ -f "package.json" ]; then
        echo -e "${BLUE}   📦 Instalando dependencias...${NC}"
        npm install --production > /dev/null 2>&1
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}   ✅ Dependencias instaladas${NC}"
        else
            echo -e "${RED}   ❌ Error instalando dependencias${NC}"
            cd "$LAMBDAS_DIR"
            continue
        fi
    else
        echo -e "${YELLOW}   ⚠️ No se encontró package.json, omitiendo instalación${NC}"
    fi
    
    # Limpiar zip anterior
    rm -f "$LAMBDAS_DIR/$lambda.zip"
    
    # Crear zip
    echo -e "${BLUE}   🗜️ Creando archivo ZIP...${NC}"
    zip -r "$LAMBDAS_DIR/$lambda.zip" . \
        -x "*.git*" \
        -x "*.zip" \
        -x "*.log" \
        -x "node_modules/.cache/*" \
        -x "*.md" \
        -x "*.test.js" \
        -x "*.spec.js" \
        -x ".gitignore" \
        -x ".npmignore" \
        -x "package-lock.json" \
        > /dev/null 2>&1
    
    if [ $? -eq 0 ] && [ -f "$LAMBDAS_DIR/$lambda.zip" ]; then
        SIZE=$(du -h "$LAMBDAS_DIR/$lambda.zip" | cut -f1)
        echo -e "${GREEN}   ✅ ZIP creado: $lambda.zip (${SIZE})${NC}"
    else
        echo -e "${RED}   ❌ Error creando ZIP${NC}"
    fi
    
    cd "$LAMBDAS_DIR"
done

echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✅ Proceso completado!${NC}"
echo -e "${YELLOW}📊 Resumen de archivos generados en $LAMBDAS_DIR/:${NC}"

# Mostrar tamaño de todos los zips creados
for lambda in "${lambdas[@]}"; do
    if [ -f "$LAMBDAS_DIR/$lambda.zip" ]; then
        SIZE=$(du -h "$LAMBDAS_DIR/$lambda.zip" | cut -f1)
        echo -e "   ${GREEN}✓ $lambda.zip${NC} (${SIZE})"
    else
        echo -e "   ${RED}✗ $lambda.zip${NC} (no generado)"
    fi
done

echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}🎉 Listo para desplegar con Terraform!${NC}"
echo -e "${YELLOW}👉 Siguiente paso: cd terraform && terraform apply${NC}"