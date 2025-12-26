# ZyraApp

App iOS (SwiftUI) + Firebase (Auth/Firestore/Functions) + integraciones (Stripe, Fintoc).

## Requisitos

- Xcode (recomendado: versión reciente compatible con tu macOS)
- Node.js `20` (para Cloud Functions)
- Firebase CLI (`firebase-tools`)
- Cuenta/proyecto en Firebase

## Levantar la app iOS

1. Abre el proyecto en Xcode:

   - `ZyraApp.xcodeproj`

2. Configura Firebase:

   - Asegúrate de tener `GoogleService-Info.plist` para tu proyecto Firebase.
   - Si el archivo no corresponde al proyecto activo, reemplázalo por el correcto.

3. Selecciona un simulador/dispositivo y ejecuta (`Run`).

## Firebase Cloud Functions

Las funciones están en `./functions`.

### Variables de entorno

1. Copia el template:

   - `functions/.env.template` -> `functions/.env`

2. Completa los valores requeridos:

   - `GMAIL_EMAIL`
   - `GMAIL_PASSWORD` (recomendado: contraseña de aplicación de Gmail)
   - `PROJECT_ID`
   - `STORAGE_BUCKET`
   - `STRIPE_SECRET_KEY` (si aplica)

> No commitees `.env`.

### Instalar dependencias

Desde la carpeta `functions`:

- `npm install`

### Emulador

Desde la raíz del repo o desde `functions`:

- `firebase emulators:start --only functions`

Por defecto:

- Functions: `http://127.0.0.1:5001`

### Deploy

Desde `functions`:

- `npm run deploy`

## Arquitectura (Clean Architecture + MVVM)

La app está organizada por **Features**, y cada feature normalmente separa responsabilidades en capas **Presentation / Domain / Data**.

### Estructura real del proyecto

```text
/ZyraApp
  /ZyraApp.xcodeproj
  /ZyraApp
    /App
      App.swift
      AppDelegate.swift
      ContentView.swift
      /Presentation
    /Core
      /Ads
      /Components
      /Security
      /Theme
      /Utils
    /UI
      /Components
      /Theme
    /Features
      /AIAdvisor
      /Auth
      /Banking
      /Budgets
      /Cards
      /Categories
      /Dashboard
      /Movements
      /Notifications
      /Onboarding
      /Premium
      /Profile
      /Reports
      /SavingsGoals
      /Settings
      /Subscription
  /functions
    index.js
    stripe.js
    .env.template
```

### Estructura interna de una Feature (ejemplo: Banking)

```text
ZyraApp/Features/Banking
  /Presentation
    /Views
    /ViewModels
  /Domain
    /Entities
    /UseCases
    /Repositories (protocolos)
    /Errors
  /Data
    /Repositories (implementaciones)
    /Services (API/Firebase/Fintoc)
    /Models (DTOs)
    /Mappers
    /Config
```

### Qué va en cada capa

- **Presentation**
  - Views SwiftUI + ViewModels (MVVM)
  - Maneja estado/UI, navegación, validaciones de interfaz
- **Domain**
  - Entidades, casos de uso y contratos (protocolos)
  - Regla: no depende de Firebase/API/UI
- **Data**
  - Implementa los repositorios del Domain
  - Lógica de integración (Firebase/Fintoc/Stripe), modelos y mappers

### Regla de dependencias

- `Presentation` depende de `Domain`
- `Data` depende de `Domain`
- `Domain` no depende de capas externas

