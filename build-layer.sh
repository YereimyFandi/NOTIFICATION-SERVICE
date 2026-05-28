#!/bin/bash

# Colores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}📦 Construyendo Lambda Layer para notification-service${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"

# Obtener la ruta absoluta del script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NOTIFICATION_SERVICE_DIR="$SCRIPT_DIR"
LAMBDAS_DIR="$NOTIFICATION_SERVICE_DIR/lambdas"
LAYER_DIR="$NOTIFICATION_SERVICE_DIR/layer"

echo -e "${YELLOW}📂 Directorio base: $NOTIFICATION_SERVICE_DIR${NC}"
echo -e "${YELLOW}📂 Lambdas dir: $LAMBDAS_DIR${NC}"
echo -e "${YELLOW}📂 Layer dir: $LAYER_DIR${NC}"

# Verificar que existe la carpeta lambdas/shared
if [ ! -d "$LAMBDAS_DIR/shared" ]; then
    echo -e "${RED}❌ Error: No existe $LAMBDAS_DIR/shared${NC}"
    exit 1
fi

# Limpiar layer anterior
echo -e "${YELLOW}🧹 Limpiando layer anterior...${NC}"
rm -rf "$LAYER_DIR"
mkdir -p "$LAYER_DIR/nodejs"

# Verificar si existe package.json en lambdas/shared
if [ -f "$LAMBDAS_DIR/shared/package.json" ]; then
    echo -e "${YELLOW}📋 package.json encontrado, copiando a nodejs/...${NC}"
    cp "$LAMBDAS_DIR/shared/package.json" "$LAYER_DIR/nodejs/"
    echo -e "${GREEN}   ✅ package.json copiado${NC}"
else
    echo -e "${YELLOW}   ⚠️ No se encuentra package.json, creando por defecto...${NC}"
    cat > "$LAYER_DIR/nodejs/package.json" << 'EOF'
{
  "name": "notification-service-shared",
  "version": "1.0.0",
  "type": "module",
  "dependencies": {
    "@aws-sdk/client-dynamodb": "^3.540.0",
    "@aws-sdk/lib-dynamodb": "^3.540.0",
    "@aws-sdk/client-ses": "^3.540.0",
    "@aws-sdk/client-s3": "^3.540.0",
    "@aws-sdk/client-sqs": "^3.540.0"
  }
}
EOF
    echo -e "${GREEN}   ✅ package.json creado por defecto${NC}"
fi

# Copiar todo el contenido de shared a nodejs/shared (excepto package.json)
echo -e "${YELLOW}📋 Copiando código compartido a nodejs/shared/...${NC}"
mkdir -p "$LAYER_DIR/nodejs/shared"
cp -r "$LAMBDAS_DIR/shared"/. "$LAYER_DIR/nodejs/shared/" 2>/dev/null
rm -f "$LAYER_DIR/nodejs/shared/package.json"

FILE_COUNT=$(find "$LAYER_DIR/nodejs/shared" -type f | wc -l)
echo -e "${GREEN}   ✅ $FILE_COUNT archivos copiados a nodejs/shared/${NC}"

# Instalar dependencias
echo -e "${YELLOW}📦 Instalando dependencias del layer...${NC}"
cd "$LAYER_DIR/nodejs"
npm install --omit=dev > /dev/null 2>&1
if [ $? -eq 0 ]; then
    echo -e "${GREEN}   ✅ Dependencias instaladas correctamente${NC}"
else
    echo -e "${RED}   ❌ Error instalando dependencias${NC}"
    exit 1
fi
cd ../..

# Contar módulos instalados
if [ -d "$LAYER_DIR/nodejs/node_modules" ]; then
    MODULE_COUNT=$(find "$LAYER_DIR/nodejs/node_modules" -maxdepth 1 -type d | wc -l)
    echo -e "${GREEN}   ✅ $((MODULE_COUNT - 1)) módulos instalados${NC}"
fi

# Crear zip del layer
echo -e "${YELLOW}🗜️ Creando notification-shared-layer.zip...${NC}"
cd "$LAYER_DIR"
rm -f "$NOTIFICATION_SERVICE_DIR/notification-shared-layer.zip"
zip -r "$NOTIFICATION_SERVICE_DIR/notification-shared-layer.zip" nodejs/ > /dev/null 2>&1
cd ..

if [ $? -eq 0 ] && [ -f "$NOTIFICATION_SERVICE_DIR/notification-shared-layer.zip" ]; then
    SIZE=$(du -h "$NOTIFICATION_SERVICE_DIR/notification-shared-layer.zip" | cut -f1)
    echo -e "${GREEN}   ✅ notification-shared-layer.zip creado (${SIZE})${NC}"
else
    echo -e "${RED}   ❌ Error creando el layer${NC}"
    exit 1
fi

# Verificar contenido del zip
echo -e "${YELLOW}📋 Verificando contenido del layer:${NC}"
if unzip -l "$NOTIFICATION_SERVICE_DIR/notification-shared-layer.zip" 2>/dev/null | grep -q "nodejs/package.json"; then
    echo -e "${GREEN}   ✅ package.json encontrado en la raíz de nodejs/${NC}"
else
    echo -e "${RED}   ❌ package.json NO está en la raíz de nodejs/${NC}"
fi

SHARED_COUNT=$(unzip -l "$NOTIFICATION_SERVICE_DIR/notification-shared-layer.zip" 2>/dev/null | grep "nodejs/shared/" | wc -l)
echo -e "${BLUE}   📊 $SHARED_COUNT archivos en nodejs/shared/${NC}"

echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✅ Layer de notification-service construido exitosamente${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"