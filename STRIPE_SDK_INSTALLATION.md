# Instalación de Stripe SDK - Guía Paso a Paso

## ✅ Archivos Creados

- `PaymentService.swift` - Servicio para comunicarse con Cloud Functions

## 📦 Paso 1: Instalar Stripe SDK con Swift Package Manager

### Desde Xcode:

1. **Abre el proyecto en Xcode:**
   ```bash
   open /Users/damii/Documents/ZyraApp/ZyraApp.xcodeproj
   ```

2. **Agregar Stripe Package:**
   - Ve a menú: **File → Add Package Dependencies...**
   - En el campo de búsqueda, pega: `https://github.com/stripe/stripe-ios`
   - Selecciona versión: **23.0.0** o superior
   - Marca estos productos:
     - ✅ **Stripe**
     - ✅ **StripePaymentSheet**
   - Presiona **Add Package**

3. **Espera a que Xcode descargue el paquete** (puede tomar 1-2 minutos)

## ⚙️ Paso 2: Configurar Stripe en AppDelegate

1. **Abre `AppDelegate.swift`**

2. **Agrega el import al inicio:**
   ```swift
   import Stripe
   ```

3. **En el método `application(_:didFinishLaunchingWithOptions:)`, agrega:**
   ```swift
   // Configurar Stripe
   StripeAPI.defaultPublishableKey = "pk_test_51Sf91pIoLUfTHis8hNykfkAVN8272ybuwFYtBU4LJcacJckakhMMH0VkUgCCwrPvlw9rA2u6RZ2ypekG7CFNkC8O00ppTC27Du"
   ```

## 🔧 Paso 3: Actualizar PremiumView

1. **Abre `PremiumView.swift`**

2. **Agrega imports:**
   ```swift
   import StripePaymentSheet
   ```

3. **Agrega propiedades:**
   ```swift
   @State private var paymentSheet: PaymentSheet?
   @State private var isProcessingPayment = false
   private let paymentService = PaymentService()
   ```

4. **Reemplaza el botón "Obtener Premium" con:**
   ```swift
   Button(action: {
       Task {
           await presentPaymentSheet()
       }
   }) {
       HStack {
           if isProcessingPayment {
               ProgressView()
                   .tint(.white)
           } else {
               Image(systemName: "crown.fill")
               Text("Obtener Premium")
                   .font(.system(size: 18, weight: .bold))
           }
       }
       .foregroundColor(.white)
       .frame(maxWidth: .infinity)
       .padding()
       .background(
           LinearGradient(
               colors: [Color(hex: "#5B259F"), Color(hex: "#7B3FC9")],
               startPoint: .leading,
               endPoint: .trailing
           )
       )
       .cornerRadius(16)
       .shadow(color: Color(hex: "#5B259F").opacity(0.4), radius: 10, x: 0, y: 5)
   }
   .disabled(isProcessingPayment)
   ```

5. **Agrega estas funciones al final de la vista:**
   ```swift
   private func presentPaymentSheet() async {
       isProcessingPayment = true
       
       do {
           // Obtener client secret del backend
           let response = try await paymentService.createPaymentIntent()
           
           // Configurar Payment Sheet
           var configuration = PaymentSheet.Configuration()
           configuration.merchantDisplayName = "Zyra App"
           configuration.allowsDelayedPaymentMethods = false
           configuration.appearance = createPaymentSheetAppearance()
           
           // Crear Payment Sheet
           await MainActor.run {
               paymentSheet = PaymentSheet(
                   paymentIntentClientSecret: response.clientSecret,
                   configuration: configuration
               )
               
               // Presentar Payment Sheet
               if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                  let rootViewController = windowScene.windows.first?.rootViewController {
                   paymentSheet?.present(from: rootViewController) { result in
                       Task {
                           await handlePaymentResult(result)
                       }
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
           print("✅ [PremiumView] Payment completed")
           // Recargar suscripción para ver el cambio
           await viewModel.fetchSubscription()
           await MainActor.run {
               viewModel.successMessage = "¡Bienvenido a Premium! 🎉"
               viewModel.showSuccess = true
               isProcessingPayment = false
               
               // Cerrar vista después de 2 segundos
               DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                   dismiss()
               }
           }
           
       case .canceled:
           print("ℹ️ [PremiumView] Payment canceled by user")
           await MainActor.run {
               isProcessingPayment = false
           }
           
       case .failed(let error):
           print("❌ [PremiumView] Payment failed: \(error.localizedDescription)")
           await MainActor.run {
               viewModel.errorMessage = "Error al procesar el pago: \(error.localizedDescription)"
               viewModel.showError = true
               isProcessingPayment = false
           }
       }
   }
   
   private func createPaymentSheetAppearance() -> PaymentSheet.Appearance {
       var appearance = PaymentSheet.Appearance()
       
       // Colores personalizados
       appearance.colors.primary = UIColor(Color(hex: "#5B259F"))
       appearance.colors.background = .white
       appearance.colors.componentBackground = .systemGray6
       
       // Fuentes
       appearance.font.base = UIFont.systemFont(ofSize: 16)
       appearance.font.sizeScaleFactor = 1.0
       
       // Bordes
       appearance.cornerRadius = 12
       appearance.borderWidth = 1
       
       return appearance
   }
   ```

## 🧪 Paso 4: Probar el Pago

### Tarjetas de Prueba de Stripe:

```
✅ Visa exitosa:
   Número: 4242 4242 4242 4242
   Fecha: Cualquier fecha futura (ej: 12/25)
   CVV: Cualquier 3 dígitos (ej: 123)
   ZIP: Cualquier código (ej: 12345)

✅ Visa con 3D Secure:
   Número: 4000 0027 6000 3184
   
✅ Mastercard:
   Número: 5555 5555 5555 4444
   
✅ American Express:
   Número: 3782 822463 10005
   CVV: 4 dígitos

❌ Tarjeta que falla:
   Número: 4000 0000 0000 0002
```

### Flujo de Prueba:

1. **Abre la app**
2. **Ve a Premium View**
3. **Presiona "Obtener Premium"**
4. **Se abre Payment Sheet de Stripe**
5. **Ingresa tarjeta de prueba: 4242 4242 4242 4242**
6. **Completa el pago**
7. **Verás "¡Bienvenido a Premium! 🎉"**
8. **Funciones Premium se desbloquean automáticamente**

## 🔍 Verificar que Funciona:

1. **Tarjetas ilimitadas:** Intenta crear más de 3 tarjetas
2. **Exportación PDF:** Intenta exportar PDF (debería funcionar)
3. **Filtros avanzados:** Abre filtros avanzados (sin overlay de blur)

## ⚠️ Antes de Desplegar Cloud Functions:

1. **Agregar Secret Key al .env:**
   ```bash
   cd /Users/damii/Documents/ZyraApp/functions
   ```
   
   Edita `.env` y agrega:
   ```
   STRIPE_SECRET_KEY=sk_test_51Sf91pIoLUfTHis8StlANZJFdGi95YgVcIHbjPJKSBHG0EXkwCFnRegvemY4Hk6qE5bo40yPOudIDwAAkizux89Q00xcz9njl6
   ```

2. **Desplegar functions:**
   ```bash
   cd /Users/damii/Documents/ZyraApp
   firebase deploy --only functions
   ```

## 📝 Checklist:

- [ ] Firebase CLI instalado (`npm install -g firebase-tools`)
- [ ] Stripe SDK agregado en Xcode
- [ ] AppDelegate configurado con Publishable Key
- [ ] PaymentService.swift creado
- [ ] PremiumView actualizado con Payment Sheet
- [ ] Secret Key agregada al .env
- [ ] Cloud Functions desplegadas
- [ ] Probado con tarjeta de prueba

## 🎉 ¡Listo!

Una vez completados todos los pasos, tendrás un sistema completo de pagos con Stripe integrado en tu app.
