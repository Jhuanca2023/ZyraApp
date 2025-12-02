#!/bin/bash

# Script para configurar y desplegar Firebase Functions
# Ejecuta este script desde Terminal: bash configurar-y-desplegar.sh

echo "🚀 Configurando Firebase Functions para Zyra App"
echo ""

# Colores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Paso 1: Login (debes hacerlo manualmente primero)
echo -e "${YELLOW}Paso 1: Verificando login en Firebase...${NC}"
if npx firebase-tools projects:list &>/dev/null; then
    echo -e "${GREEN}✅ Ya estás logueado en Firebase${NC}"
else
    echo -e "${YELLOW}⚠️  Necesitas hacer login primero. Ejecuta:${NC}"
    echo "   npx firebase-tools login"
    echo ""
    read -p "Presiona Enter después de hacer login..."
fi

# Paso 2: Configurar Gmail
echo ""
echo -e "${YELLOW}Paso 2: Configurando Gmail...${NC}"
read -p "Ingresa tu email de Gmail: " GMAIL_EMAIL

# La contraseña ya la tenemos
GMAIL_PASSWORD="gcfnhugcdswcfxwq"

echo "Configurando credenciales de Gmail..."
npx firebase-tools functions:config:set gmail.email="$GMAIL_EMAIL" gmail.password="$GMAIL_PASSWORD"

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Gmail configurado correctamente${NC}"
else
    echo -e "${YELLOW}⚠️  Error al configurar Gmail. Verifica tus credenciales.${NC}"
    exit 1
fi

# Paso 3: Desplegar
echo ""
echo -e "${YELLOW}Paso 3: Desplegando Functions...${NC}"
echo "Esto puede tardar 2-5 minutos..."
npx firebase-tools deploy --only functions

if [ $? -eq 0 ]; then
    echo ""
    echo -e "${GREEN}✅ ¡Todo listo! Las functions están desplegadas${NC}"
    echo ""
    echo "Ahora puedes:"
    echo "1. Abrir tu app en Xcode"
    echo "2. Registrar un nuevo usuario"
    echo "3. Revisar el email - deberías ver el diseño personalizado de Zyra 🎨"
else
    echo -e "${YELLOW}⚠️  Error al desplegar. Revisa los mensajes de error arriba.${NC}"
    exit 1
fi

