# Integración de Belvo - Bancos Peruanos

## 🎯 Propósito de Belvo en la App

Belvo permite a los usuarios de ZyraApp:

1. **Sincronizar automáticamente transacciones bancarias reales** de sus bancos peruanos
2. **Obtener saldos actualizados** de todas sus cuentas bancarias
3. **Categorizar gastos automáticamente** sin registro manual
4. **Ver movimientos en tiempo real** de BCP, Interbank, BBVA, Scotiabank, etc.

**NO es solo para registrar gastos** - es para **automatizar completamente** el seguimiento financiero.

---

## 🏦 Bancos Peruanos Soportados

El widget de Belvo está configurado para mostrar **solo bancos peruanos**:

- **BCP** (Banco de Crédito del Perú)
- **Interbank**
- **BBVA**
- **Scotiabank**
- **Banco Pichincha**
- **Banco Falabella**
- **Y más bancos peruanos disponibles en Belvo**

---

## 🔄 Flujo Correcto de Conexión

### Para Usuarios Nuevos:

1. **Usuario se registra** → No tiene cuentas bancarias conectadas
2. **Va a "Mis Cuentas"** o hace clic en "Sincronizar Bancos" desde el Dashboard
3. **Se abre BankSelectionView** → Vista limpia con botón "Sincronizar Bancos"
4. **Click en "Sincronizar Bancos"** → Se abre el widget de Belvo
5. **Widget muestra solo bancos peruanos** → Usuario elige qué banco conectar
6. **Usuario ingresa credenciales** → Belvo conecta de forma segura
7. **Conexión exitosa** → La app sincroniza cuentas y transacciones automáticamente

### Ubicación del Botón "Conectar Bancos":

✅ **Correcto:**
- Vista "Mis Cuentas" (`AccountsListView`)
- Dashboard cuando no hay movimientos (con mensaje claro)
- Perfil/Configuración

❌ **Incorrecto:**
- Vista de tarjetas (las tarjetas son diferentes a cuentas bancarias)
- Como acción principal del Dashboard

---

## 🔧 Configuración Técnica

### Ambiente Sandbox vs Producción

**Sandbox (Desarrollo):**
```swift
BelvoConfig.shared.environment = .sandbox
```
- Usa bancos de prueba
- **IMPORTANTE:** El sandbox puede venir con cuentas precargadas para testing
- Esto es **normal en desarrollo**, pero no sucederá en producción

**Producción (Usuarios Reales):**
```swift
BelvoConfig.shared.environment = .production
```
- Usa bancos reales peruanos
- **Sin cuentas precargadas** - cada usuario conecta sus propios bancos
- Requiere credenciales de producción de Belvo

### Widget Configurado para Perú

El widget está configurado con:
```swift
country_codes: "PE"  // Solo bancos peruanos
locale: "es"         // Interfaz en español
```

---

## 📱 Vistas Principales

### 1. BankSelectionView
- Vista simplificada que abre el widget de Belvo
- Muestra bancos disponibles (BCP, Interbank, BBVA, Scotiabank)
- Un solo botón: "Sincronizar Bancos"

### 2. AccountsListView
- Muestra cuentas bancarias **realmente conectadas** por el usuario
- Botón "+" para agregar más bancos
- Lista vacía si no hay conexiones

### 3. Dashboard
- Muestra movimientos de cuentas conectadas
- Botón "Sincronizar Bancos" solo si no hay movimientos

---

## 🔐 Seguridad

- Las credenciales bancarias **nunca se almacenan en la app**
- Belvo maneja toda la autenticación de forma segura
- Conexión encriptada end-to-end
- Cumple con estándares PCI-DSS

---

## 🐛 Problema del Sandbox (Cuentas Precargadas)

**Síntoma:**
Cuando un usuario nuevo se registra en sandbox, ya aparecen 10 cuentas conectadas automáticamente.

```
✅ [BankingViewModel] Loaded 10 connected banks
💳 [BankingViewModel] Loading accounts...
✅ [BankingViewModel] Loaded 10 accounts
```

**Causa:**
El sandbox de Belvo viene con **datos de prueba precargados** para facilitar el desarrollo y testing.

**Soluciones:**

### Opción 1: Limpiar desde la App (Más Fácil)

1. Abre la app en modo **DEBUG**
2. Ve a **Ajustes → Cuentas Conectadas**
3. Scroll hasta el botón rojo: **"Limpiar Sandbox"**
4. Presiona el botón y confirma
5. **Espera ~20 segundos** (elimina 1 banco cada 2 segundos)
6. ✅ Todas las cuentas precargadas se eliminarán

**Notas importantes:**
- Este botón **solo aparece en DEBUG** y se elimina automáticamente en producción
- Si ves error "Request was throttled", espera 1 minuto y vuelve a intentar
- El proceso elimina las cuentas que puede y continúa aunque algunas fallen

### Opción 2: Script de Terminal

Ejecuta el script incluido:

```bash
cd /Users/damii/Documents/ZyraApp/Scripts
chmod +x clean_belvo_sandbox.sh

# Edita el script y agrega tus credenciales
nano clean_belvo_sandbox.sh

# Ejecuta
./clean_belvo_sandbox.sh
```

### Opción 3: API Manual

```bash
# 1. Obtener lista de links
curl -X GET "https://sandbox.belvo.com/api/links/" \
  -u "SECRET_ID:SECRET_PASSWORD"

# 2. Eliminar cada link (reemplaza LINK_ID)
curl -X DELETE "https://sandbox.belvo.com/api/links/LINK_ID/" \
  -u "SECRET_ID:SECRET_PASSWORD"
```

### ⚠️ Importante

- Esto **solo afecta al sandbox** de desarrollo
- En **producción**, cada usuario tiene sus propios links separados
- No hay cuentas precargadas en producción

---

## 📊 Diferencia: Tarjetas vs Cuentas Bancarias

| Característica | Tarjetas (Manual) | Cuentas Bancarias (Belvo) |
|----------------|-------------------|---------------------------|
| Registro | Manual por usuario | Automático vía Belvo |
| Transacciones | Usuario las ingresa | Sincronizadas automáticamente |
| Saldo | Usuario lo actualiza | Actualizado en tiempo real |
| Ubicación | Vista "Mis Tarjetas" | Vista "Mis Cuentas" |

---

## ✅ Checklist de Implementación

- [x] Widget configurado para bancos peruanos (PE)
- [x] BankSelectionView simplificada (solo widget)
- [x] ViewModel no carga instituciones innecesariamente
- [x] Flujo de conexión claro y directo
- [ ] Credenciales de producción de Belvo configuradas
- [ ] Testing con bancos reales peruanos
- [ ] Manejo de errores de conexión bancaria

---

## 🚀 Próximos Pasos

1. **Obtener credenciales de producción de Belvo**
   - Registrarse en https://belvo.com
   - Solicitar acceso a bancos peruanos
   - Configurar en `BelvoSecrets.plist`

2. **Testing con bancos reales**
   - Probar conexión con BCP
   - Probar conexión con Interbank
   - Verificar sincronización de transacciones

3. **Optimizaciones**
   - Caché de transacciones
   - Sincronización en background
   - Notificaciones de nuevas transacciones
