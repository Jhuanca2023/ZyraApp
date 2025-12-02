# 🚀 Pasos que DEBES Hacer Tú

## ✅ Checklist de Configuración

### Paso 1: Instalar Node.js (si no lo tienes)

1. Ve a: https://nodejs.org/
2. Descarga e instala la versión LTS
3. Verifica la instalación abriendo Terminal y escribiendo:
   ```bash
   node --version
   npm --version
   ```

---

### Paso 2: Instalar Firebase CLI

Abre Terminal y ejecuta:
```bash
npm install -g firebase-tools
```

Luego inicia sesión:
```bash
firebase login
```
(Se abrirá el navegador para autenticarte)

---

### Paso 3: Configurar tu Proyecto Firebase

1. **Abre el archivo `.firebaserc`** (está en la raíz del proyecto)
2. **Reemplaza** `"tu-proyecto-firebase"` con el **ID real de tu proyecto Firebase**
   - Puedes encontrar el ID en: Firebase Console > Configuración del proyecto
   - O en tu archivo `GoogleService-Info.plist` (busca `PROJECT_ID`)

Ejemplo:
```json
{
  "projects": {
    "default": "zyra-app-12345"  // ← Tu ID real aquí
  }
}
```

---

### Paso 4: Instalar Dependencias de las Functions

Abre Terminal, ve a la carpeta functions e instala:
```bash
cd functions
npm install
```

Esto instalará todas las librerías necesarias (puede tardar 1-2 minutos).

---

### Paso 5: Configurar Gmail para Enviar Emails

#### 5.1 Crear Contraseña de Aplicación en Google

1. Ve a: https://myaccount.google.com/security
2. **Activa "Verificación en 2 pasos"** si no la tienes activada
3. Una vez activada, ve a: https://myaccount.google.com/apppasswords
4. Selecciona:
   - **Aplicación:** Correo
   - **Dispositivo:** Otro (personalizado) → escribe "Firebase Functions"
5. Haz clic en **"Generar"**
6. **Copia la contraseña de 16 caracteres** (sin espacios)
   - Ejemplo: `abcd efgh ijkl mnop` → copia `abcdefghijklmnop`

#### 5.2 Configurar en Firebase

Vuelve a Terminal (desde la raíz del proyecto) y ejecuta:
```bash
firebase functions:config:set gmail.email="TU-EMAIL@gmail.com" gmail.password="TU-CONTRASEÑA-DE-16-CARACTERES"
```

**Reemplaza:**
- `TU-EMAIL@gmail.com` → Tu email de Gmail
- `TU-CONTRASEÑA-DE-16-CARACTERES` → La contraseña que copiaste en el paso anterior

Ejemplo real:
```bash
firebase functions:config:set gmail.email="damii@gmail.com" gmail.password="abcdefghijklmnop"
```

---

### Paso 6: Actualizar la URL en el Código (Opcional pero Recomendado)

1. Abre el archivo: `functions/index.js`
2. Busca la línea que dice:
   ```javascript
   url: 'https://tu-dominio.com/email-verified',
   ```
3. Reemplázala con tu dominio real o déjala como está si no tienes dominio aún
   - Si no tienes dominio, puedes usar: `https://tu-proyecto.web.app/email-verified`

---

### Paso 7: Desplegar las Functions

Desde la raíz del proyecto, ejecuta:
```bash
firebase deploy --only functions
```

Esto puede tardar 2-5 minutos. Verás un mensaje como:
```
✔  functions[sendVerificationEmail] Successful create operation.
```

---

### Paso 8: Probar que Funciona

1. Abre tu app en Xcode
2. Registra un nuevo usuario
3. Revisa el email del usuario registrado
4. Deberías ver el email con el diseño personalizado de Zyra

---

## ⚠️ Si Algo Sale Mal

### Error: "Project not found"
- Verifica que el ID en `.firebaserc` sea correcto
- Asegúrate de estar logueado: `firebase login`

### Error: "Invalid login" al enviar email
- Verifica que la contraseña de aplicación sea correcta (16 caracteres, sin espacios)
- Asegúrate de que la verificación en 2 pasos esté activada

### Los emails van a spam
- Esto es normal al principio
- Marca el email como "No es spam" en Gmail
- Para mejor deliverability, configura un dominio personalizado (ver `CONFIGURACION_EMAIL.md`)

### Error al instalar npm
- Asegúrate de tener Node.js instalado: `node --version`
- Si no funciona, reinstala Node.js desde nodejs.org

---

## 📋 Resumen Rápido

```bash
# 1. Instalar Firebase CLI
npm install -g firebase-tools
firebase login

# 2. Configurar proyecto (editar .firebaserc manualmente)

# 3. Instalar dependencias
cd functions
npm install
cd ..

# 4. Configurar Gmail
firebase functions:config:set gmail.email="tu-email@gmail.com" gmail.password="tu-app-password"

# 5. Desplegar
firebase deploy --only functions
```

---

## 🎯 ¿Necesitas Ayuda?

Si tienes problemas en algún paso, dime en qué paso estás y qué error te sale, y te ayudo a solucionarlo.

