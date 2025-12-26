# Zyra App

Aplicación iOS de billetera digital inteligente desarrollada en SwiftUI. Zyra te permite gestionar tus finanzas personales, conectar cuentas bancarias mediante Fintoc, y controlar tus suscripciones.

## 🚀 Características Principales

*   **Autenticación Robusta**:
    *   Registro e inicio de sesión con Email/Contraseña.
    *   Integración social con **Google** y **Facebook**.
    *   Autenticación biométrica con **FaceID**.
*   **Gestión Financiera (Banking)**:
    *   **Conexión Bancaria**: Integración con **Fintoc API** para sincronizar cuentas y movimientos bancarios automáticamente.
    *   **Categorización Inteligente**: Sistema que categoriza tus gastos de forma automática.
*   **Gestión de Gastos**:
    *   Creación y seguimiento de **Presupuestos** por categoría.
    *   Visualización de **Movimientos** (Ingresos/Gastos).
    *   Gestión de **Tarjetas** manuales y conectadas.
*   **Suscripciones (Premium)**:
    *   Integración con **Stripe** para planes de suscripción.
    *   Funciones exclusivas para usuarios Premium (Exportación PDF/Excel, filtros avanzados).
*   **Notificaciones**: Sistema de alertas para movimientos y límites de presupuesto.
*   **Perfil de Usuario**: Gestión de cuenta y configuración de seguridad.

## 📱 Tecnologías

*   **iOS SDK**: 17.0+
*   **Lenguaje**: Swift 5.9+
*   **UI Framework**: SwiftUI
*   **Arquitectura**: MVVM + Clean Architecture (Data, Domain, Presentation layers)
*   **Backend & Cloud**:
    *   **Firebase Auth**: Gestión de usuarios.
    *   **Firebase Firestore**: Base de datos NoSQL en tiempo real.
    *   **Firebase Cloud Functions**: Lógica de servidor serverless.
*   **Integraciones de Terceros**:
    *   **Fintoc**: Agregación bancaria (Chile/Perú).
    *   **Stripe**: Pasarela de pagos y suscripciones.

## 🏗️ Estructura del Proyecto

```text
ZyraApp/
├── ZyraApp/                  # Código fuente principal
│   ├── App/                  # Configuración de la App (Entry point, Coordinators)
│   ├── Core/                 # Utilidades, Extensiones, Managers (Theme, Constants)
│   ├── Features/             # Módulos funcionales de la app
│   │   ├── Auth/             # Login, Registro, Recuperación
│   │   ├── Banking/          # Integración Fintoc, Cuentas bancarias
│   │   ├── Budgets/          # Presupuestos
│   │   ├── Cards/            # Gestión de Tarjetas
│   │   ├── Categories/       # Categorías de gasto
│   │   ├── Dashboard/        # Vista principal
│   │   ├── Movements/        # Lista de movimientos
│   │   ├── Notifications/    # Centro de notificaciones
│   │   ├── Profile/          # Perfil de usuario
│   │   └── Subscription/     # Integración Stripe Premium
│   └── UI/                   # Componentes UI reutilizables (Botones, Inputs, Cards)
└── functions/                # Firebase Cloud Functions (Node.js/TypeScript)
```

## 🔧 Configuración e Instalación

### Requisitos Previos
*   Xcode 15.0 o superior.
*   Cuenta de Apple Developer (para capacidades como Sign in with Apple/Notificaciones).
*   CocoaPods (si se requieren dependencias externas no SPM).

### Pasos
1.  **Clonar el repositorio**:
    ```bash
    git clone <url-del-repo>
    ```
2.  **Configuración de Firebase**:
    *   Asegúrate de tener el archivo `GoogleService-Info.plist` en la raíz del target `ZyraApp`.
3.  **Abrir el proyecto**:
    *   Abre `ZyraApp.xcodeproj` en Xcode.
4.  **Dependencias**:
    *   Espera a que Swift Package Manager (SPM) termine de resolver las dependencias (Firebase, Stripe, Fintoc, Facebook SDK, etc.).
5.  **Ejecutar**:
    *   Selecciona un simulador (ej. iPhone 15 Pro) y presiona `Cmd + R`.

## 🌿 Ramas

*   `main`: Código estable para producción.
*   `dev`: Rama principal de desarrollo. Los nuevos features se integran aquí.
*   `feature/*`: Ramas para nuevas funcionalidades (ej. `feature/ajustes-generales`).
*   `fix/*`: Ramas para corrección de errores.

## 📝 Notas de Desarrollo

*   **Preview en Xcode**: Para que las Previews funcionen correctamente, los ViewModels utilizan una inicialización `lazy` de Firestore para evitar crashes en tiempo de diseño.
*   **Fintoc Widget**: La conexión bancaria requiere el uso del Widget web de Fintoc, que devuelve un `link_token` manejado por el `FintocAPIService`.
