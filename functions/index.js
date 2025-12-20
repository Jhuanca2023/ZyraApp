const functions = require('firebase-functions');
const admin = require('firebase-admin');
const nodemailer = require('nodemailer');
const fetch = require('node-fetch');
const path = require('path');

require('dotenv').config({ path: path.resolve(__dirname, '.env') });
const requiredVars = ['GMAIL_EMAIL', 'GMAIL_PASSWORD', 'PROJECT_ID', 'STORAGE_BUCKET'];
const missingVars = requiredVars.filter(varName => !process.env[varName]);

if (missingVars.length > 0) {
  console.error('❌ Faltan variables de entorno requeridas:', missingVars.join(', '));
  throw new Error(`Configuración faltante: ${missingVars.join(', ')}`);
}


if (!admin.apps.length) {
  try {
    admin.initializeApp({
      credential: admin.credential.applicationDefault(),
      projectId: process.env.PROJECT_ID,
      storageBucket: process.env.STORAGE_BUCKET
    });
    console.log('✅ Firebase Admin inicializado correctamente');
  } catch (error) {
    console.error('❌ Error al inicializar Firebase Admin:', error);
    throw error;
  }
}


const emailConfig = {
  email: process.env.GMAIL_EMAIL.trim(),
  password: process.env.GMAIL_PASSWORD.trim()
};

console.log('📧 Configurando transporte de correo con:', emailConfig.email);


const transporter = nodemailer.createTransport({
  service: 'gmail',
  auth: {
    user: emailConfig.email,
    pass: emailConfig.password
  },
  pool: true,
  maxConnections: 1,
  rateDelta: 20000,
  rateLimit: 5
});

const getVerificationEmailTemplate = (verificationLink, username) => {
  return `
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Verifica tu cuenta - Zyra</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif; background-color: #f5f5f7; padding: 20px; color: #333; line-height: 1.6; }
        .email-container { max-width: 600px; margin: 0 auto; background-color: #ffffff; border-radius: 16px; overflow: hidden; box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1); }
        .header-image { width: 100%; max-height: 200px; object-fit: cover; }
        .content { padding: 40px 30px; }
        .greeting { font-size: 24px; font-weight: 600; color: #1d1d1f; margin-bottom: 20px; text-align: center; }
        .welcome-text { font-size: 18px; color: #333; margin-bottom: 20px; text-align: center; }
        .message { font-size: 16px; line-height: 1.6; color: #555; margin-bottom: 20px; }
        .content-image { width: 100%; max-width: 400px; margin: 20px auto; display: block; border-radius: 12px; }
        .button-container { text-align: center; margin: 30px 0; }
        .verify-button { display: inline-block; background: linear-gradient(135deg, #4a6cf7 0%, #6a11cb 100%); color: #ffffff; text-decoration: none; padding: 16px 40px; border-radius: 30px; font-size: 16px; font-weight: 600; box-shadow: 0 4px 12px rgba(106, 17, 203, 0.3); transition: all 0.3s ease; }
        .verify-button:hover { transform: translateY(-2px); box-shadow: 0 6px 16px rgba(106, 17, 203, 0.4); }
        .footer { background-color: #f8f9fa; padding: 30px; text-align: center; border-top: 1px solid #e5e5e7; }
        .footer-logo { width: 120px; margin-bottom: 20px; }
        .footer-text { font-size: 13px; color: #6e6e73; line-height: 1.6; margin-bottom: 10px; }
        .footer-link { color: #4a6cf7; text-decoration: none; font-weight: 500; }
        .conditions { margin-top: 30px; padding-top: 20px; border-top: 1px solid #e5e5e7; font-size: 12px; color: #86868b; line-height: 1.5; }
        @media only screen and (max-width: 600px) { .content { padding: 25px 20px; } .greeting { font-size: 22px; } .welcome-text { font-size: 16px; } .verify-button { padding: 14px 30px; font-size: 15px; } }
    </style>
</head>
<body>
    <div class="email-container">
        <img src="${BANNER_URL}" alt="Bienvenido a Zyra" class="header-image">
        <div class="content">
            <h1 class="greeting">¡Bienvenido a Zyra!</h1>
            <p class="welcome-text">Hola ${username || 'Usuario'}, gracias por registrarte</p>
            <p class="message">Estamos emocionados de tenerte como parte de nuestra comunidad. Por favor verifica tu dirección de correo electrónico.</p>
            <img src="${CONTENT_URL}" alt="Mejora tu experiencia financiera" class="content-image">
            <div class="button-container">
                <a href="${verificationLink}" class="verify-button">Verificar mi correo</a>
            </div>
            <p style="font-size: 14px; color: #666; text-align: center; margin-top: 30px;">Si no has creado una cuenta en Zyra, puedes ignorar este mensaje.</p>
        </div>
        <div class="footer">
            <img src="${FOOTER_URL}" alt="Logo de Zyra" class="footer-logo">
            <p class="footer-text">Zyra - Tu billetera digital inteligente</p>
            <div class="conditions">© ${new Date().getFullYear()} Zyra. Todos los derechos reservados.</div>
        </div>
    </div>
</body>
</html>
  `;
};

// --- NEW TEMPLATE FOR PASSWORD RESET ---
const getPasswordResetEmailTemplate = (resetLink, username) => {
  return `
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Recupera tu contraseña - Zyra</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif; background-color: #f5f5f7; padding: 20px; color: #333; line-height: 1.6; }
        .email-container { max-width: 600px; margin: 0 auto; background-color: #ffffff; border-radius: 16px; overflow: hidden; box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1); }
        .header-image { width: 100%; max-height: 200px; object-fit: cover; }
        .content { padding: 40px 30px; }
        .greeting { font-size: 24px; font-weight: 600; color: #1d1d1f; margin-bottom: 20px; text-align: center; }
        .welcome-text { font-size: 18px; color: #333; margin-bottom: 20px; text-align: center; }
        .message { font-size: 16px; line-height: 1.6; color: #555; margin-bottom: 20px; }
        .button-container { text-align: center; margin: 30px 0; }
        .reset-button { display: inline-block; background: linear-gradient(135deg, #ff416c 0%, #ff4b2b 100%); color: #ffffff; text-decoration: none; padding: 16px 40px; border-radius: 30px; font-size: 16px; font-weight: 600; box-shadow: 0 4px 12px rgba(255, 75, 43, 0.3); transition: all 0.3s ease; }
        .reset-button:hover { transform: translateY(-2px); box-shadow: 0 6px 16px rgba(255, 75, 43, 0.4); }
        .footer { background-color: #f8f9fa; padding: 30px; text-align: center; border-top: 1px solid #e5e5e7; }
        .footer-logo { width: 120px; margin-bottom: 20px; }
        .footer-text { font-size: 13px; color: #6e6e73; line-height: 1.6; margin-bottom: 10px; }
        .conditions { margin-top: 30px; padding-top: 20px; border-top: 1px solid #e5e5e7; font-size: 12px; color: #86868b; line-height: 1.5; }
        @media only screen and (max-width: 600px) { .content { padding: 25px 20px; } .greeting { font-size: 22px; } .welcome-text { font-size: 16px; } .reset-button { padding: 14px 30px; font-size: 15px; } }
    </style>
</head>
<body>
    <div class="email-container">
        <img src="${BANNER_URL}" alt="Zyra Header" class="header-image">
        <div class="content">
            <h1 class="greeting">Recuperación de Contraseña</h1>
            <p class="welcome-text">Hola ${username || 'Usuario'},</p>
            <p class="message">Hemos recibido una solicitud para restablecer la contraseña de tu cuenta de Zyra.</p>
            <p class="message">Si no fuiste tú quien solicitó este cambio, puedes ignorar este correo de forma segura. Tu cuenta sigue protegida.</p>
            <div class="button-container">
                <a href="${resetLink}" class="reset-button">Restablecer Contraseña</a>
            </div>
            <p class="message" style="text-align: center; font-size: 14px; margin-top: 20px;">Este enlace expirará en 1 hora por razones de seguridad.</p>
        </div>
        <div class="footer">
            <img src="${FOOTER_URL}" alt="Logo de Zyra" class="footer-logo">
            <p class="footer-text">Zyra - Tu billetera digital inteligente</p>
            <div class="conditions">© ${new Date().getFullYear()} Zyra. Todos los derechos reservados.</div>
        </div>
    </div>
</body>
</html>
  `;
};
// Image URLs (Cloudinary)
const BANNER_URL = 'https://res.cloudinary.com/di5qdlgr7/image/upload/v1764960567/bannerzyra1_zpokp3.png';
const CONTENT_URL = 'https://res.cloudinary.com/di5qdlgr7/image/upload/v1764960675/zyramejora_zq3rbu.png';
const FOOTER_URL = 'https://res.cloudinary.com/di5qdlgr7/image/upload/v1764960650/Image_pvhir5.png';

exports.sendVerificationEmail = functions.auth.user().onCreate(async (user) => {
  try {
    const actionCodeSettings = {
      url: 'https://zyra-873d8.web.app/email-verified',
      handleCodeInApp: false,
    };

    const link = await admin.auth().generateEmailVerificationLink(user.email, actionCodeSettings);

    let username = '';
    try {
      const userDoc = await admin.firestore().collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        username = userDoc.data().username || '';
      }
    } catch (error) {
      console.log('Error obteniendo username:', error);
    }

    const mailOptions = {
      from: `"Zyra" <${process.env.GMAIL_EMAIL}>`,
      to: user.email,
      subject: '¡Bienvenido a Zyra - Verifica tu cuenta!',
      html: getVerificationEmailTemplate(link, username),
      headers: {
        'X-Priority': '1',
        'X-MSMail-Priority': 'High',
        'Importance': 'high',
      }
    };

    await transporter.sendMail(mailOptions);
    console.log(`Email de verificación enviado a: ${user.email}`);
    return null;
  } catch (error) {
    console.error('Error enviando email de verificación:', error);
    return null;
  }
});

// --- EXPORT NEW FUNCTION: sendCustomPasswordReset (v1 onCall) ---
exports.sendCustomPasswordReset = functions.https.onCall(async (data, context) => {
  console.log('🚀 Iniciando sendCustomPasswordReset (onCall)...');

  const email = data.email;

  if (!email) {
    console.error('❌ Email no proporcionado');
    throw new functions.https.HttpsError('invalid-argument', 'El correo electrónico es requerido.');
  }

  try {
    console.log(`📧 Intentando enviar correo a: ${email}`);
    const link = await admin.auth().generatePasswordResetLink(email);
    console.log('🔗 Link generado correctamente');

    // Try to get username if user exists
    let username = 'Usuario';
    try {
      const userRecord = await admin.auth().getUserByEmail(email);
      const userDoc = await admin.firestore().collection('users').doc(userRecord.uid).get();
      if (userDoc.exists) {
        username = userDoc.data().username || 'Usuario';
      }
    } catch (e) {
      console.log('⚠️ Error obteniendo usuario (no crítico):', e.message);
    }

    const mailOptions = {
      from: `"Zyra Support" <${process.env.GMAIL_EMAIL}>`,
      to: email,
      subject: 'Restablece tu contraseña - Zyra',
      html: getPasswordResetEmailTemplate(link, username)
    };

    console.log('📨 Enviando correo a través de transporter...');
    await transporter.sendMail(mailOptions);
    console.log('✅ Correo enviado exitosamente');
    return { success: true };

  } catch (error) {
    console.error('❌ Error CRÍTICO en sendCustomPasswordReset:', error);
    throw new functions.https.HttpsError('internal', `No se pudo enviar el correo: ${error.message}`);
  }
});

// Stripe Functions
const stripeFunctions = require('./stripe');
exports.createPaymentIntent = stripeFunctions.createPaymentIntent;
exports.createPremiumSubscription = stripeFunctions.createPremiumSubscription;
exports.stripeWebhook = stripeFunctions.stripeWebhook;
exports.cancelPremiumSubscription = stripeFunctions.cancelPremiumSubscription;
