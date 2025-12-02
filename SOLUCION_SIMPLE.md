# 📧 Solución Simple: Personalizar Email en Firebase Console

## ✅ Opción 1: Personalizar Template en Firebase (SIN código)

Esta es la forma MÁS SIMPLE y no requiere instalar nada.

### Pasos:

1. **Ve a Firebase Console:**
   - https://console.firebase.google.com/
   - Selecciona tu proyecto: `zyra-873d8`

2. **Ve a Authentication:**
   - En el menú lateral, haz clic en **"Authentication"**
   - Luego haz clic en la pestaña **"Templates"**

3. **Personaliza el Email de Verificación:**
   - Haz clic en **"Email address verification"**
   - Puedes cambiar:
     - **Subject (Asunto):** "Verifica tu cuenta de Zyra - Tu billetera digital"
     - **Body (Cuerpo):** Personaliza el texto del mensaje
     - **Action URL:** Puedes personalizar el enlace

4. **Guarda los cambios**

### Limitaciones:
- ✅ Puedes cambiar texto y asunto
- ❌ NO puedes usar HTML completo
- ❌ NO puedes cambiar colores/diseño visual
- ✅ Pero es suficiente para que no parezca genérico

---

## 🎨 Opción 2: Cloud Functions (Diseño Completo)

Si quieres un diseño profesional completo con HTML, necesitas Cloud Functions.

**IMPORTANTE:** Las Cloud Functions NO son parte de tu app iOS. Son código que corre en el servidor de Firebase.

### ¿Por qué necesitas Node.js?

- Node.js se instala en tu **Mac** (tu computadora)
- NO se instala en Xcode ni en tu app iOS
- Solo lo necesitas para **desplegar** las functions una vez
- Después, las functions corren automáticamente en Firebase

### Analogía:
- Tu app iOS (Swift) = El cliente (el restaurante)
- Cloud Functions (Node.js) = La cocina (el servidor)
- Desplegar con `npm` = Construir la cocina una vez
- Después, la cocina funciona sola

---

## 🤔 ¿Cuál Elegir?

### Usa Opción 1 si:
- ✅ Quieres algo rápido y simple
- ✅ Solo necesitas cambiar el texto
- ✅ No te importa el diseño visual básico

### Usa Opción 2 si:
- ✅ Quieres un diseño profesional completo
- ✅ Quieres que parezca una app financiera seria
- ✅ No te molesta instalar Node.js (solo una vez)

---

## 💡 Recomendación

**Empieza con la Opción 1** (Firebase Console):
1. Es instantáneo
2. No requiere instalar nada
3. Ya mejora el aspecto del email

**Si después quieres más diseño**, entonces configuramos las Cloud Functions.

---

## 🚀 Para Evitar Spam (Ambas Opciones)

1. **Configura un dominio personalizado:**
   - Firebase Console > Authentication > Templates
   - Haz clic en "Customize domain"
   - Sigue las instrucciones para configurar DNS

2. **Marca como "No es spam":**
   - Cuando recibas el primer email, márcalo como "No es spam" en Gmail
   - Esto ayuda a mejorar la reputación

