#!/bin/bash

# Script para limpiar todos los links precargados del sandbox de Belvo
# Esto elimina las cuentas de prueba que vienen por defecto

echo "🧹 Limpiando sandbox de Belvo..."
echo ""

# Configuración - REEMPLAZA CON TUS CREDENCIALES
BELVO_SECRET_ID="tu_secret_id_aqui"
BELVO_SECRET_PASSWORD="tu_secret_password_aqui"
BELVO_URL="https://sandbox.belvo.com"

# Crear autenticación básica
AUTH=$(echo -n "$BELVO_SECRET_ID:$BELVO_SECRET_PASSWORD" | base64)

echo "📡 Obteniendo lista de links..."
LINKS=$(curl -s -X GET "$BELVO_URL/api/links/" \
  -H "Authorization: Basic $AUTH" \
  -H "Content-Type: application/json")

# Extraer IDs de links
LINK_IDS=$(echo $LINKS | grep -o '"id":"[^"]*"' | cut -d'"' -f4)

if [ -z "$LINK_IDS" ]; then
    echo "✅ No hay links para eliminar"
    exit 0
fi

echo "🔍 Links encontrados:"
echo "$LINK_IDS"
echo ""

# Eliminar cada link
for LINK_ID in $LINK_IDS; do
    echo "🗑️  Eliminando link: $LINK_ID"
    curl -s -X DELETE "$BELVO_URL/api/links/$LINK_ID/" \
      -H "Authorization: Basic $AUTH" \
      -H "Content-Type: application/json"
    echo "   ✅ Eliminado"
done

echo ""
echo "✨ Sandbox limpio! Ahora no deberían aparecer cuentas precargadas."
echo ""
echo "⚠️  NOTA: Esto solo funciona en SANDBOX. En producción cada usuario tiene sus propios links."
