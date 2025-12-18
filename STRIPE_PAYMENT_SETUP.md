# Configuración de Stripe Payment - Guía Completa

## Parte 1: Backend (Cloud Functions) ✅ COMPLETADO

### Archivos Creados:
- ✅ `functions/stripe.js` - Funciones de Stripe
- ✅ `functions/package.json` - Actualizado con dependencia de Stripe
- ✅ `functions/index.js` - Exporta funciones de Stripe

### Funciones Disponibles:

1. **createPaymentIntent** - Crea Payment Intent para capturar pago
2. **createPremiumSubscription** - Activa Premium después del pago
3. **cancelPremiumSubscription** - Cancela suscripción
4. **stripeWebhook** - Maneja eventos de Stripe

## Parte 2: Instalar Dependencias del Backend

### Paso 1: Instalar Stripe en Cloud Functions

```bash
cd /Users/damii/Documents/ZyraApp/functions
npm install
```

Esto instalará Stripe y todas las dependencias.

### Paso 2: Agregar Stripe Secret Key al .env

Edita el archivo `functions/.env` y agrega:

```
STRIPE_SECRET_KEY=sk_test_51Sf91pIoLUfTHis8StlANZJFdGi95YgVcIHbjPJKSBHG0EXkwCFnRegvemY4Hk6qE5bo40yPOudIDwAAkizux89Q00xcz9njl6
```

### Paso 3: Desplegar Cloud Functions

```bash
cd /Users/damii/Documents/ZyraApp
firebase deploy --only functions
```

## Parte 3: iOS - Instalar Stripe SDK

### Paso 1: Agregar Stripe SDK con CocoaPods

1. Abre el archivo `Podfile` en `/Users/damii/Documents/ZyraApp/`

2. Agrega esta línea dentro del target 'ZyraApp':

```ruby
pod 'Stripe', '~> 23.0'
pod 'StripePaymentSheet', '~> 23.0'
```

3. Ejecuta en terminal:

```bash
cd /Users/damii/Documents/ZyraApp
pod install
```

### Paso 2: Configurar Stripe en AppDelegate

Agrega al inicio de `AppDelegate.swift`:

```swift
import Stripe
```

En el método `application(_:didFinishLaunchingWithOptions:)`, agrega:

```swift
StripeAPI.defaultPublishableKey = "pk_test_51Sf91pIoLUfTHis8hNykfkAVN8272ybuwFYtBU4LJcacJckakhMMH0VkUgCCwrPvlw9rA2u6RZ2ypekG7CFNkC8O00ppTC27Du"
```

## Parte 4: Implementar Payment Sheet en iOS

### Crear PaymentService.swift

```swift
import Foundation
import FirebaseFunctions
import StripePaymentSheet

class PaymentService {
    private let functions = Functions.functions()
    
    func createPaymentIntent() async throws -> String {
        let callable = functions.httpsCallable("createPaymentIntent")
        let result = try await callable.call([
            "amount": 999, // $9.99 en centavos
            "currency": "usd"
        ])
        
        guard let data = result.data as? [String: Any],
              let clientSecret = data["clientSecret"] as? String else {
            throw PaymentError.invalidResponse
        }
        
        return clientSecret
    }
    
    func confirmPayment(paymentIntentId: String) async throws {
        let callable = functions.httpsCallable("createPremiumSubscription")
        _ = try await callable.call([
            "paymentIntentId": paymentIntentId
        ])
    }
}

enum PaymentError: LocalizedError {
    case invalidResponse
    case paymentFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Respuesta inválida del servidor"
        case .paymentFailed:
            return "El pago no pudo ser procesado"
        }
    }
}
```

### Actualizar PremiumView para usar Payment Sheet

En `PremiumView.swift`, agregar:

```swift
import StripePaymentSheet

// Agregar estas propiedades
@State private var paymentSheet: PaymentSheet?
@State private var isProcessingPayment = false
private let paymentService = PaymentService()

// Modificar el botón "Obtener Premium"
Button(action: {
    Task {
        await presentPaymentSheet()
    }
}) {
    // ... UI del botón
}

// Agregar esta función
private func presentPaymentSheet() async {
    isProcessingPayment = true
    
    do {
        // Obtener client secret del backend
        let clientSecret = try await paymentService.createPaymentIntent()
        
        // Configurar Payment Sheet
        var configuration = PaymentSheet.Configuration()
        configuration.merchantDisplayName = "Zyra App"
        configuration.allowsDelayedPaymentMethods = false
        
        // Crear Payment Sheet
        await MainActor.run {
            paymentSheet = PaymentSheet(
                paymentIntentClientSecret: clientSecret,
                configuration: configuration
            )
            
            // Presentar Payment Sheet
            paymentSheet?.present(from: UIApplication.shared.windows.first?.rootViewController) { result in
                Task {
                    await handlePaymentResult(result)
                }
            }
        }
    } catch {
        await MainActor.run {
            viewModel.errorMessage = error.localizedDescription
            viewModel.showError = true
            isProcessingPayment = false
        }
    }
}

private func handlePaymentResult(_ result: PaymentSheetResult) async {
    switch result {
    case .completed:
        // Pago exitoso - confirmar en backend
        do {
            // Aquí necesitarías el paymentIntentId del resultado
            await viewModel.fetchSubscription()
            await MainActor.run {
                viewModel.successMessage = "¡Bienvenido a Premium! 🎉"
                viewModel.showSuccess = true
                isProcessingPayment = false
            }
        } catch {
            await MainActor.run {
                viewModel.errorMessage = error.localizedDescription
                viewModel.showError = true
                isProcessingPayment = false
            }
        }
        
    case .canceled:
        await MainActor.run {
            isProcessingPayment = false
        }
        
    case .failed(let error):
        await MainActor.run {
            viewModel.errorMessage = error.localizedDescription
            viewModel.showError = true
            isProcessingPayment = false
        }
    }
}
```

## Parte 5: Testing

### Tarjetas de Prueba de Stripe

```
Visa exitosa: 4242 4242 4242 4242
Visa con 3D Secure: 4000 0027 6000 3184
Mastercard: 5555 5555 5555 4444
Amex: 3782 822463 10005

Fecha: Cualquier fecha futura
CVV: Cualquier 3 dígitos
ZIP: Cualquier código postal
```

### Flujo de Prueba:

1. Usuario presiona "Obtener Premium"
2. Se abre Payment Sheet de Stripe
3. Usuario ingresa tarjeta de prueba
4. Stripe procesa el pago
5. Backend confirma y activa Premium
6. Usuario ve "¡Bienvenido a Premium!"
7. Funciones Premium se desbloquean

## Parte 6: Comandos Necesarios

### 1. Instalar dependencias del backend:
```bash
cd /Users/damii/Documents/ZyraApp/functions
npm install
```

### 2. Desplegar Cloud Functions:
```bash
cd /Users/damii/Documents/ZyraApp
firebase deploy --only functions
```

### 3. Instalar Stripe SDK en iOS:
```bash
cd /Users/damii/Documents/ZyraApp
pod install
```

### 4. Abrir proyecto con CocoaPods:
```bash
open ZyraApp.xcworkspace
```

## Notas Importantes

⚠️ **Seguridad:**
- La Secret Key NUNCA debe estar en el código iOS
- Solo el backend (Cloud Functions) usa la Secret Key
- El cliente iOS solo usa la Publishable Key

⚠️ **Modo Test:**
- Todas las claves son de prueba
- No se realizarán cargos reales
- Usa tarjetas de prueba de Stripe

⚠️ **Producción:**
- Cambiar a claves de producción en Stripe Dashboard
- Actualizar .env con claves de producción
- Redesplegar Cloud Functions
- Actualizar Publishable Key en iOS

## Próximos Pasos

1. ✅ Backend creado (Cloud Functions)
2. ⏳ Instalar dependencias: `npm install`
3. ⏳ Agregar STRIPE_SECRET_KEY al .env
4. ⏳ Desplegar functions: `firebase deploy --only functions`
5. ⏳ Agregar Stripe SDK al Podfile
6. ⏳ Ejecutar: `pod install`
7. ⏳ Crear PaymentService.swift
8. ⏳ Actualizar PremiumView con Payment Sheet
9. ⏳ Probar con tarjetas de prueba

## Soporte

- Documentación Stripe iOS: https://stripe.com/docs/payments/accept-a-payment?platform=ios
- Payment Sheet Guide: https://stripe.com/docs/payments/payment-sheet
- Cloud Functions: https://firebase.google.com/docs/functions
