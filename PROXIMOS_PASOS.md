# 🚀 Próximos Pasos - Configuración de Emails

## ✅ Lo que ya está hecho:
- ✅ Node.js instalado (v24.11.1)
- ✅ Dependencias de functions instaladas

## 📋 Lo que necesitas hacer ahora:

### Paso 1: Instalar Firebase CLI

Abre **Terminal** en tu Mac y ejecuta:

```bash
sudo npm install -g firebase-tools
```

Te pedirá tu contraseña de Mac. Escríbela y presiona Enter.

**Alternativa (sin sudo):**
Si prefieres no usar sudo, puedes usar `npx` cada vez:
```bash
npx firebase-tools login
```

---

### Paso 2: Iniciar sesión en Firebase

En Terminal, ejecuta:

```bash
firebase login
```

O si usas npx:
```bash
npx firebase-tools login
```

Se abrirá tu navegador para autenticarte. Selecciona tu cuenta de Google.

---

### Paso 3: Configurar Gmail para enviar emails

#### 3.1 Crear Contraseña de Aplicación

1. Ve a: https://myaccount.google.com/apppasswords
2. Si no tienes "Verificación en 2 pasos" activada, actívala primero
3. Genera una nueva contraseña:
   - **Aplicación:** Correo
   - **Dispositivo:** Otro (personalizado) → escribe "Firebase"
4. **Copia la contraseña de 16 caracteres** (sin espacios)

#### 3.2 Configurar en Firebase

En Terminal, ejecuta (reemplaza con tus datos reales):

```bash
firebase functions:config:set gmail.email="TU-EMAIL@gmail.com" gmail.password="TU-CONTRASEÑA-16-CARACTERES"
```

Ejemplo:
```bash
firebase functions:config:set gmail.email="damii@gmail.com" gmail.password="abcdefghijklmnop"
```

---

### Paso 4: Desplegar las Functions

Desde la raíz del proyecto (donde está el archivo `.firebaserc`):

```bash
cd /Users/damii/Documents/ZyraApp
firebase deploy --only functions
```

O si usas npx:
```bash
npx firebase-tools deploy --only functions
```

Esto puede tardar 2-5 minutos. Verás un mensaje de éxito cuando termine.

---

### Paso 5: Probar

1. Abre tu app en Xcode
2. Registra un nuevo usuario
3. Revisa el email del usuario registrado
4. Deberías ver el email con el diseño profesional de Zyra 🎨

---

## ⚠️ Si algo sale mal:

### Error: "firebase: command not found"
- Instala Firebase CLI: `sudo npm install -g firebase-tools`
- O usa: `npx firebase-tools` en lugar de `firebase`

### Error: "Project not found"
- Verifica que `.firebaserc` tenga: `"default": "zyra-873d8"`

### Error: "Invalid login" al enviar email
- Verifica que la contraseña de aplicación sea correcta (16 caracteres, sin espacios)
- Asegúrate de que la verificación en 2 pasos esté activada

### Los emails van a spam
- Es normal al principio
- Marca como "No es spam" en Gmail
- Para mejor deliverability, configura un dominio personalizado (ver `CONFIGURACION_EMAIL.md`)

---

## 💡 Tip Rápido

Puedes ver los logs de las functions para debuggear:
```bash
firebase functions:log
```

---

## ✅ Checklist Final

- [ ] Firebase CLI instalado
- [ ] Login en Firebase hecho
- [ ] Contraseña de aplicación de Gmail creada
- [ ] Configuración de Gmail en Firebase hecha
- [ ] Functions desplegadas
- [ ] Email de prueba recibido

¡Avísame cuando completes cada paso y te ayudo con el siguiente! 🚀

