# 📧 Configuración de Emails Personalizados para Zyra

## 🎯 Objetivo

Configurar emails de verificación personalizados que:
- ✅ Tengan un diseño profesional financiero
- ✅ Lleguen directamente a la bandeja de entrada (no a spam)
- ✅ Reflejen la marca de Zyra

## 🚀 Pasos de Configuración

### Paso 1: Instalar Node.js y Firebase CLI

```bash
# Verificar si tienes Node.js
node --version

# Si no lo tienes, instálalo desde: https://nodejs.org/

# Instalar Firebase CLI
npm install -g firebase-tools
firebase login
```

### Paso 2: Configurar el Proyecto

1. Edita `.firebaserc` y reemplaza `"tu-proyecto-firebase"` con tu proyecto real
2. Ve a la carpeta `functions`:
   ```bash
   cd functions
   npm install
   ```

### Paso 3: Configurar Gmail para Envío de Emails

#### Opción A: Usar Gmail (Más fácil para empezar)

1. **Crear Contraseña de Aplicación:**
   - Ve a: https://myaccount.google.com/security
   - Activa "Verificación en 2 pasos" si no está activada
   - Ve a "Contraseñas de aplicaciones"
   - Genera una nueva para "Correo"
   - Copia la contraseña de 16 caracteres

2. **Configurar en Firebase:**
   ```bash
   firebase functions:config:set gmail.email="tu-email@gmail.com" gmail.password="tu-app-password-de-16-caracteres"
   ```

#### Opción B: Usar un Servicio Profesional (Recomendado para producción)

**SendGrid (Gratis hasta 100 emails/día):**
1. Regístrate en: https://sendgrid.com/
2. Crea una API Key
3. Modifica `functions/index.js` para usar SendGrid en lugar de Nodemailer

**Mailgun (Gratis hasta 5,000 emails/mes):**
1. Regístrate en: https://www.mailgun.com/
2. Verifica tu dominio
3. Obtén tu API key
4. Modifica el código para usar Mailgun

### Paso 4: Configurar Dominio Personalizado (Para evitar spam)

#### En Firebase Console:

1. Ve a **Authentication > Templates**
2. Haz clic en **"Customize domain"**
3. Agrega tu dominio personalizado (ej: `auth.tudominio.com`)
4. Sigue las instrucciones para configurar DNS

#### Configurar DNS:

Agrega estos registros en tu proveedor de DNS:

**SPF Record:**
```
Tipo: TXT
Nombre: @ (o tu subdominio)
Valor: v=spf1 include:_spf.google.com include:sendgrid.net ~all
```

**DKIM:**
- Firebase te dará las claves DKIM específicas
- Agrégalas como registros TXT en tu DNS

**DMARC:**
```
Tipo: TXT
Nombre: _dmarc
Valor: v=DMARC1; p=quarantine; rua=mailto:admin@tudominio.com
```

### Paso 5: Desplegar las Funciones

```bash
# Desde la raíz del proyecto
firebase deploy --only functions
```

### Paso 6: Verificar que Funciona

1. Registra un nuevo usuario en la app
2. Revisa tu bandeja de entrada (y spam inicialmente)
3. Si va a spam, marca como "No es spam" para mejorar la reputación

## 🎨 Personalizar el Diseño del Email

Edita el archivo `functions/index.js`, función `getVerificationEmailTemplate()`:

- **Colores:** Cambia los gradientes púrpura por tus colores de marca
- **Logo:** Agrega una imagen de logo en el header
- **Texto:** Personaliza los mensajes
- **Estilo:** Modifica el CSS dentro del template

## 🔍 Verificar que los Emails Llegan Correctamente

### Checklist:

- [ ] El email tiene el diseño correcto
- [ ] El enlace de verificación funciona
- [ ] El email llega a la bandeja de entrada (no spam)
- [ ] El remitente muestra "Zyra" correctamente
- [ ] El asunto es claro y profesional

### Si los emails van a spam:

1. **Verifica SPF/DKIM/DMARC:** Usa herramientas como:
   - https://mxtoolbox.com/spf.aspx
   - https://mxtoolbox.com/dkim.aspx

2. **Mejora la reputación:**
   - Envía emails solo a usuarios que se registraron
   - No envíes demasiados emails seguidos
   - Usa un servicio profesional (SendGrid/Mailgun)

3. **Contenido del email:**
   - Evita palabras spam (gratis, urgente, etc.)
   - Incluye enlace de desuscripción
   - HTML bien formateado

## 🛠️ Solución de Problemas

### Error: "Invalid login"
- Verifica que la contraseña de aplicación sea correcta
- Asegúrate de que la verificación en 2 pasos esté activada

### Error: "Function deployment failed"
- Verifica que Node.js 18 esté instalado
- Ejecuta `npm install` en la carpeta functions
- Revisa los logs: `firebase functions:log`

### Los emails no se envían
- Verifica que la función esté desplegada: `firebase functions:list`
- Revisa los logs: `firebase functions:log`
- Verifica que el trigger `onCreate` esté activo

## 📚 Recursos Adicionales

- [Firebase Functions Docs](https://firebase.google.com/docs/functions)
- [Nodemailer Docs](https://nodemailer.com/about/)
- [SendGrid Best Practices](https://sendgrid.com/resource/email-deliverability-best-practices/)
- [Email Deliverability Guide](https://www.mailgun.com/blog/email-deliverability-guide/)

## 💡 Próximos Pasos

1. Configurar dominio personalizado
2. Migrar a SendGrid o Mailgun para mejor deliverability
3. Agregar tracking de aperturas de email
4. Personalizar más templates (recuperación de contraseña, etc.)

