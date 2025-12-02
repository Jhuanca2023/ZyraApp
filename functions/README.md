# Cloud Functions para Zyra App

Este directorio contiene las Cloud Functions de Firebase para enviar emails personalizados de verificación.

## 🚀 Configuración Inicial

### 1. Instalar dependencias

```bash
cd functions
npm install
```

### 2. Configurar Firebase CLI

Si no tienes Firebase CLI instalado:

```bash
npm install -g firebase-tools
firebase login
```

### 3. Configurar el proyecto

Edita el archivo `.firebaserc` y reemplaza `"tu-proyecto-firebase"` con el ID de tu proyecto de Firebase.

### 4. Configurar credenciales de Gmail

Para enviar emails desde Gmail, necesitas crear una "Contraseña de aplicación":

1. Ve a tu cuenta de Google: https://myaccount.google.com/
2. Activa la verificación en 2 pasos si no la tienes activada
3. Ve a "Seguridad" > "Contraseñas de aplicaciones"
4. Genera una nueva contraseña de aplicación para "Correo"
5. Copia la contraseña generada

Luego configura las variables en Firebase:

```bash
firebase functions:config:set gmail.email="tu-email@gmail.com" gmail.password="tu-app-password"
```

O si prefieres usar variables de entorno (más seguro):

```bash
# En tu archivo .env (no subir a git)
GMAIL_EMAIL=tu-email@gmail.com
GMAIL_PASSWORD=tu-app-password
```

### 5. Desplegar las funciones

```bash
firebase deploy --only functions
```

## 📧 Personalización del Email

El template del email está en `index.js` en la función `getVerificationEmailTemplate()`. Puedes personalizar:

- Colores y diseño
- Texto y mensajes
- Logo y branding
- Enlaces y call-to-actions

## 🔒 Evitar Spam - Configuración Importante

Para que los emails lleguen a la bandeja de entrada y no a spam, necesitas:

### Opción 1: Usar un dominio personalizado (Recomendado)

1. **Configurar dominio en Firebase Auth:**
   - Ve a Firebase Console > Authentication > Templates
   - Configura un dominio personalizado para los emails

2. **Configurar registros DNS:**
   - SPF: `v=spf1 include:_spf.google.com ~all`
   - DKIM: Configura las claves DKIM que Firebase te proporciona
   - DMARC: Crea un registro DMARC en tu DNS

### Opción 2: Usar un servicio de email profesional

Puedes reemplazar Nodemailer con servicios como:
- SendGrid
- Mailgun
- AWS SES
- Postmark

Estos servicios tienen mejor reputación y menos probabilidad de ir a spam.

### Opción 3: Mejores prácticas actuales

El código ya incluye:
- Headers apropiados (X-Priority, Importance)
- HTML bien formateado y responsive
- Texto claro y profesional
- Enlaces de desuscripción

## 🧪 Probar localmente

```bash
firebase emulators:start --only functions
```

## 📝 Notas

- La función se ejecuta automáticamente cuando se crea un nuevo usuario
- Si el envío del email falla, no afecta el registro del usuario
- Los logs se pueden ver con: `firebase functions:log`

## 🔄 Actualizar después de cambios

```bash
firebase deploy --only functions:sendVerificationEmail
```

