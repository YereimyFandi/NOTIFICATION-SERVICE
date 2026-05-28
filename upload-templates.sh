#!/bin/bash

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}📤 Subiendo plantillas a S3...${NC}"

# Obtener nombre del bucket desde Terraform
cd terraform
BUCKET_NAME=$(terraform output -raw template_bucket_name)
cd ..

if [ -z "$BUCKET_NAME" ]; then
    echo -e "${YELLOW}⚠️ No se pudo obtener el bucket. Despliega primero Terraform.${NC}"
    exit 1
fi

# Subir cada plantilla
for template in templates/*.html; do
    filename=$(basename "$template")
    echo "   Subiendo $filename..."
    aws s3 cp "$template" "s3://$BUCKET_NAME/$filename"
done

echo -e "${GREEN}✅ Plantillas subidas exitosamente a s3://$BUCKET_NAME/${NC}"