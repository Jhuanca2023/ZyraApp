# Zyra App 💜

Aplicación iOS de billetera digital desarrollada en SwiftUI.

## 🚀 Características

- Autenticación de usuarios con Firebase
- Registro e inicio de sesión
- Verificación de email personalizada
- Diseño moderno y profesional

## 📱 Tecnologías

- **SwiftUI** - Framework de UI
- **Firebase Auth** - Autenticación
- **Firebase Firestore** - Base de datos
- **Firebase Functions** - Backend functions para emails personalizados

## 🏗️ Estructura del Proyecto

```
ZyraApp/
├── ZyraApp/              # Código principal de la app iOS
│   ├── App/              # Punto de entrada de la app
│   ├── Features/         # Features de la app
│   │   ├── Auth/         # Autenticación
│   │   └── Onboarding/   # Onboarding
│   ├── UI/               # Componentes UI reutilizables
│   └── Core/             # Utilidades y código compartido
└── functions/            # Cloud Functions de Firebase
```

## 🔧 Configuración

### Requisitos

- Xcode 15.0+
- iOS 17.0+
- Swift 5.9+

### Instalación

1. Clona el repositorio
2. Abre `ZyraApp.xcodeproj` en Xcode
3. Configura Firebase (ver `GoogleService-Info.plist`)
4. Ejecuta la app

## 📧 Configuración de Emails

Para configurar los emails personalizados de verificación, consulta:
- `CONFIGURACION_EMAIL.md` - Guía completa
- `PROXIMOS_PASOS.md` - Pasos rápidos
- `SOLUCION_SIMPLE.md` - Solución simple sin Cloud Functions

## 🌿 Ramas

- `main` - Código de producción
- `dev` - Desarrollo principal
- `feature/correos` - Feature de emails personalizados

## 📝 Licencia

[Tu licencia aquí]

