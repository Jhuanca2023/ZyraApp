# Integración de Stripe - Plan Premium

## Descripción General

La aplicación ZyraApp ahora incluye un sistema de suscripción premium usando Stripe. Los usuarios gratuitos tienen funcionalidades limitadas, mientras que los usuarios premium tienen acceso completo.

## Credenciales de Stripe (Modo Test)

```
Public Key: pk_test_51Sf91pIoLUfTHis8hNykfkAVN8272ybuwFYtBU4LJcacJckakhMMH0VkUgCCwrPvlw9rA2u6RZ2ypekG7CFNkC8O00ppTC27Du
Secret Key: sk_test_51Sf91pIoLUfTHis8StlANZJFdGi95YgVcIHbjPJKSBHG0EXkwCFnRegvemY4Hk6qE5bo40yPOudIDwAAkizux89Q00xcz9njl6
```

**⚠️ IMPORTANTE:** Estas son claves de prueba. No se realizarán cargos reales.

## Planes de Suscripción

### Plan Gratuito
- **Precio:** $0/mes
- **Límite de tarjetas:** 3 tarjetas virtuales
- **Funciones:**
  - Funciones básicas
  - Soporte por email

### Plan Premium
- **Precio:** $9.99/mes
- **Límite de tarjetas:** Ilimitadas
- **Funciones:**
  - Tarjetas virtuales ilimitadas
  - Exportación de PDF ✨
  - Análisis avanzado
  - Soporte prioritario
  - Sin anuncios

## Arquitectura

### Estructura de Archivos

```
Features/
└── Subscription/
    ├── Data/
    │   ├── Config/
    │   │   └── StripeConfig.swift
    │   ├── Models/
    │   │   └── StripeModels.swift
    │   ├── Services/
    │   │   └── StripeAPIService.swift
    │   └── Repositories/
    │       └── SubscriptionRepositoryImpl.swift
    ├── Domain/
    │   ├── Entities/
    │   │   └── Subscription.swift
    │   └── Repositories/
    │       └── SubscriptionRepository.swift
    └── Presentation/
        ├── ViewModels/
        │   └── SubscriptionViewModel.swift
        └── Views/
            └── PremiumView.swift
```

## Funcionalidades Implementadas

### 1. Límite de Tarjetas

**Ubicación:** `CardsViewModel.swift`

Cuando un usuario intenta crear una nueva tarjeta:
1. Se verifica el número actual de tarjetas
2. Se consulta el plan del usuario
3. Si alcanzó el límite (3 para gratuito), se muestra un prompt para actualizar a Premium
4. Si es Premium, puede crear tarjetas ilimitadas

```swift
// Verificación automática antes de crear tarjeta
let canCreate = try await subscriptionRepository.canCreateCard(
    userId: userId, 
    currentCardCount: currentCardCount
)

if !canCreate {
    cardLimitReached = true
    showPremiumRequired = true
    return false
}
```

### 2. Paywall de Exportación PDF

**Ubicación:** `ExportOptionsView.swift`

Cuando un usuario intenta exportar a PDF:
1. Se verifica si tiene plan Premium
2. Si es gratuito, se muestra la vista Premium con un ícono de corona
3. Si es Premium, se permite la exportación

```swift
Button(action: {
    if subscriptionViewModel.canExportPDF() {
        onExport(.pdf)
    } else {
        showPremiumView = true
    }
})
```

### 3. Vista de Premium

**Ubicación:** `PremiumView.swift`

Muestra:
- Plan actual del usuario
- Lista de funciones Premium
- Precio ($9.99/mes)
- Botón para actualizar o cancelar suscripción
- Indicador de modo test

## Servicios de Stripe

### StripeAPIService

Maneja todas las llamadas a la API de Stripe:

```swift
// Crear cliente
func createCustomer(email: String, name: String) async throws -> StripeCustomer

// Obtener cliente
func getCustomer(customerId: String) async throws -> StripeCustomer

// Crear suscripción
func createSubscription(customerId: String, priceId: String) async throws -> StripeSubscription

// Obtener suscripción
func getSubscription(subscriptionId: String) async throws -> StripeSubscription

// Cancelar suscripción
func cancelSubscription(subscriptionId: String) async throws -> StripeSubscription

// Crear Payment Intent
func createPaymentIntent(amount: Int, currency: String, customerId: String) async throws -> StripePaymentIntent
```

## Repositorio de Suscripciones

### SubscriptionRepository

```swift
// Obtener suscripción del usuario
func getUserSubscription(userId: String) async throws -> UserSubscription

// Crear suscripción Premium
func createPremiumSubscription(userId: String, email: String, name: String) async throws -> UserSubscription

// Cancelar suscripción
func cancelSubscription(userId: String) async throws -> UserSubscription

// Verificar si puede crear tarjeta
func canCreateCard(userId: String, currentCardCount: Int) async throws -> Bool

// Verificar si puede exportar PDF
func canExportPDF(userId: String) async throws -> Bool
```

## Base de Datos (Firestore)

### Colección: `subscriptions`

```json
{
  "id": "sub_xxx",
  "userId": "user_xxx",
  "plan": "premium", // "free" o "premium"
  "status": "active", // "free", "active", "canceled", "past_due", "trialing"
  "stripeCustomerId": "cus_xxx",
  "stripeSubscriptionId": "sub_xxx",
  "currentPeriodStart": "2025-01-01T00:00:00Z",
  "currentPeriodEnd": "2025-02-01T00:00:00Z",
  "cancelAtPeriodEnd": false,
  "createdAt": "2025-01-01T00:00:00Z",
  "updatedAt": "2025-01-01T00:00:00Z"
}
```

## Flujo de Usuario

### Actualizar a Premium

1. Usuario intenta crear 4ta tarjeta o exportar PDF
2. Se muestra alert/prompt indicando que necesita Premium
3. Usuario presiona "Ver Premium"
4. Se abre `PremiumView`
5. Usuario presiona "Actualizar a Premium"
6. Se crea/obtiene cliente en Stripe
7. Se actualiza suscripción en Firestore
8. Usuario ahora tiene acceso Premium

### Cancelar Premium

1. Usuario abre `PremiumView` desde Ajustes
2. Usuario presiona "Cancelar Suscripción"
3. Se cancela en Stripe
4. Se actualiza status en Firestore a "canceled"
5. Usuario vuelve a plan gratuito

## Modo Test

**IMPORTANTE:** La aplicación está configurada en modo test de Stripe.

- No se realizarán cargos reales
- Puedes usar tarjetas de prueba de Stripe
- Todas las suscripciones son simuladas

### Tarjetas de Prueba de Stripe

```
Visa: 4242 4242 4242 4242
Mastercard: 5555 5555 5555 4444
American Express: 3782 822463 10005

Fecha de expiración: Cualquier fecha futura
CVV: Cualquier 3 dígitos
```

## Próximos Pasos (Producción)

Para usar en producción:

1. **Obtener claves de producción de Stripe:**
   - Ir a Dashboard de Stripe
   - Cambiar a modo Live
   - Copiar claves de producción

2. **Actualizar `StripeConfig.swift`:**
   ```swift
   let publishableKey = "pk_live_..."
   let secretKey = "sk_live_..."
   ```

3. **Crear productos y precios en Stripe:**
   - Crear producto "Zyra Premium"
   - Crear precio recurrente de $9.99/mes
   - Copiar el Price ID

4. **Actualizar código para usar Price ID real:**
   ```swift
   let priceId = "price_xxx" // De Stripe Dashboard
   try await stripeService.createSubscription(customerId: customerId, priceId: priceId)
   ```

5. **Implementar webhooks de Stripe:**
   - Configurar endpoint en tu backend
   - Manejar eventos: `customer.subscription.updated`, `customer.subscription.deleted`, etc.
   - Sincronizar estado con Firestore

6. **Agregar Payment Sheet de Stripe:**
   - Instalar Stripe SDK para iOS
   - Implementar Payment Sheet para capturar método de pago
   - Completar flujo de checkout

## Seguridad

⚠️ **NUNCA expongas la Secret Key en el cliente**

La Secret Key debe estar en el backend. Para producción:

1. Crear backend (Cloud Functions, Node.js, etc.)
2. Mover todas las llamadas con Secret Key al backend
3. Cliente solo usa Publishable Key
4. Cliente llama a tu backend, backend llama a Stripe

## Testing

Para probar la integración:

1. **Crear tarjeta como usuario gratuito:**
   - Crear 3 tarjetas
   - Intentar crear 4ta tarjeta
   - Verificar que aparece prompt de Premium

2. **Actualizar a Premium:**
   - Presionar "Ver Premium"
   - Presionar "Actualizar a Premium"
   - Verificar que se actualiza el plan

3. **Crear más tarjetas:**
   - Crear 4ta, 5ta, 6ta tarjeta
   - Verificar que no hay límite

4. **Exportar PDF:**
   - Como gratuito: verificar que muestra Premium
   - Como Premium: verificar que permite exportar

5. **Cancelar Premium:**
   - Abrir PremiumView
   - Cancelar suscripción
   - Verificar que vuelve a límite de 3 tarjetas

## Soporte

Para problemas con Stripe:
- Documentación: https://stripe.com/docs
- Dashboard: https://dashboard.stripe.com
- Logs: https://dashboard.stripe.com/test/logs

## Notas Adicionales

- La sincronización con Stripe se hace al cargar la suscripción
- El estado se guarda en Firestore para acceso rápido
- Los webhooks son necesarios para producción (sincronización en tiempo real)
- Considera agregar período de prueba gratuito (7 días)
