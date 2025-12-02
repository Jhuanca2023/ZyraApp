const functions = require('firebase-functions');
const admin = require('firebase-admin');
const nodemailer = require('nodemailer');

admin.initializeApp();

// Configuración del transporter de email
// IMPORTANTE: Configura estas variables en Firebase Functions Config
// firebase functions:config:set gmail.email="tu-email@gmail.com" gmail.password="tu-app-password"
const transporter = nodemailer.createTransport({
  service: 'gmail',
  auth: {
    user: functions.config().gmail?.email || process.env.GMAIL_EMAIL,
    pass: functions.config().gmail?.password || process.env.GMAIL_PASSWORD,
  },
});

// Template HTML para el email de verificación
const getVerificationEmailTemplate = (verificationLink, username) => {
  return `
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Verifica tu cuenta - Zyra</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
            background-color: #f5f5f7;
            padding: 20px;
        }
        .email-container {
            max-width: 600px;
            margin: 0 auto;
            background-color: #ffffff;
            border-radius: 16px;
            overflow: hidden;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
        }
        .header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            padding: 40px 30px;
            text-align: center;
        }
        .logo {
            font-size: 32px;
            font-weight: bold;
            color: #ffffff;
            letter-spacing: 2px;
            margin-bottom: 10px;
        }
        .tagline {
            color: rgba(255, 255, 255, 0.9);
            font-size: 14px;
            font-weight: 300;
        }
        .content {
            padding: 40px 30px;
        }
        .greeting {
            font-size: 24px;
            font-weight: 600;
            color: #1d1d1f;
            margin-bottom: 20px;
        }
        .message {
            font-size: 16px;
            line-height: 1.6;
            color: #6e6e73;
            margin-bottom: 30px;
        }
        .button-container {
            text-align: center;
            margin: 40px 0;
        }
        .verify-button {
            display: inline-block;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: #ffffff;
            text-decoration: none;
            padding: 16px 48px;
            border-radius: 12px;
            font-size: 16px;
            font-weight: 600;
            box-shadow: 0 4px 12px rgba(102, 126, 234, 0.4);
            transition: transform 0.2s;
        }
        .verify-button:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(102, 126, 234, 0.5);
        }
        .link-fallback {
            margin-top: 20px;
            padding: 20px;
            background-color: #f5f5f7;
            border-radius: 8px;
            font-size: 12px;
            color: #6e6e73;
            word-break: break-all;
        }
        .security-note {
            margin-top: 30px;
            padding: 20px;
            background-color: #fff9e6;
            border-left: 4px solid #ffc107;
            border-radius: 4px;
        }
        .security-note-title {
            font-weight: 600;
            color: #1d1d1f;
            margin-bottom: 8px;
            font-size: 14px;
        }
        .security-note-text {
            font-size: 13px;
            color: #6e6e73;
            line-height: 1.5;
        }
        .footer {
            background-color: #f5f5f7;
            padding: 30px;
            text-align: center;
            border-top: 1px solid #e5e5e7;
        }
        .footer-text {
            font-size: 12px;
            color: #6e6e73;
            line-height: 1.6;
            margin-bottom: 10px;
        }
        .footer-link {
            color: #667eea;
            text-decoration: none;
        }
        .divider {
            height: 1px;
            background-color: #e5e5e7;
            margin: 30px 0;
        }
        @media only screen and (max-width: 600px) {
            .content {
                padding: 30px 20px;
            }
            .header {
                padding: 30px 20px;
            }
            .verify-button {
                padding: 14px 36px;
                font-size: 15px;
            }
        }
    </style>
</head>
<body>
    <div class="email-container">
        <div class="header">
            <div class="logo">ZYRA</div>
            <div class="tagline">Tu billetera digital inteligente</div>
        </div>
        
        <div class="content">
            <div class="greeting">¡Hola${username ? ` ${username}` : ''}!</div>
            
            <div class="message">
                Gracias por unirte a Zyra. Estamos emocionados de tenerte como parte de nuestra comunidad financiera.
            </div>
            
            <div class="message">
                Para completar tu registro y comenzar a gestionar tu dinero de forma segura, por favor verifica tu dirección de correo electrónico haciendo clic en el botón de abajo.
            </div>
            
            <div class="button-container">
                <a href="${verificationLink}" class="verify-button">Verificar mi correo electrónico</a>
            </div>
            
            <div class="link-fallback">
                Si el botón no funciona, copia y pega este enlace en tu navegador:<br>
                ${verificationLink}
            </div>
            
            <div class="security-note">
                <div class="security-note-title">🔒 Seguridad</div>
                <div class="security-note-text">
                    Este enlace expirará en 24 horas por tu seguridad. Si no solicitaste esta cuenta, puedes ignorar este correo.
                </div>
            </div>
        </div>
        
        <div class="divider"></div>
        
        <div class="footer">
            <div class="footer-text">
                Este es un correo automático de <strong>Zyra</strong>. Por favor, no respondas a este mensaje.
            </div>
            <div class="footer-text">
                Si tienes alguna pregunta, visita nuestro 
                <a href="#" class="footer-link">centro de ayuda</a> o 
                <a href="#" class="footer-link">contáctanos</a>.
            </div>
            <div class="footer-text" style="margin-top: 20px; font-size: 11px; color: #86868b;">
                © ${new Date().getFullYear()} Zyra. Todos los derechos reservados.
            </div>
        </div>
    </div>
</body>
</html>
  `;
};

// Cloud Function que se dispara cuando se crea un nuevo usuario
exports.sendVerificationEmail = functions.auth.user().onCreate(async (user) => {
  try {
    // Generar el enlace de verificación
    const actionCodeSettings = {
      url: 'https://zyra-873d8.web.app/email-verified', // URL de tu app web de Firebase
      handleCodeInApp: false,
    };

    const link = await admin.auth().generateEmailVerificationLink(user.email, actionCodeSettings);
    
    // Obtener el username del usuario desde Firestore
    let username = '';
    try {
      const userDoc = await admin.firestore().collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        username = userDoc.data().username || '';
      }
    } catch (error) {
      console.log('Error obteniendo username:', error);
    }

    // Configurar el email
    const mailOptions = {
      from: `"Zyra" <${functions.config().gmail?.email || process.env.GMAIL_EMAIL}>`,
      to: user.email,
      subject: 'Verifica tu cuenta de Zyra - Tu billetera digital',
      html: getVerificationEmailTemplate(link, username),
      // Configuraciones importantes para evitar spam
      headers: {
        'X-Priority': '1',
        'X-MSMail-Priority': 'High',
        'Importance': 'high',
        'List-Unsubscribe': '<mailto:unsubscribe@tu-dominio.com>',
      },
    };

    // Enviar el email
    await transporter.sendMail(mailOptions);
    console.log(`Email de verificación enviado a: ${user.email}`);
    
    return null;
  } catch (error) {
    console.error('Error enviando email de verificación:', error);
    // No lanzamos el error para que el registro del usuario no falle
    return null;
  }
});

