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
const getVerificationEmailTemplate = (verificationLink, username, images = {}) => {
  const {
    bannerUrl = 'https://firebasestorage.googleapis.com/v0/b/zyra-873d8.appspot.com/o/bannerzyra1.png?alt=media&token=3d88b1ea-9eb0-4de4-80f6-0266588b9043',
    contentUrl = 'https://firebasestorage.googleapis.com/v0/b/zyra-873d8.appspot.com/o/zyramejora.png?alt=media&token=cfe01a09-0c44-46f2-a030-f57813342314',
    footerUrl = 'https://firebasestorage.googleapis.com/v0/b/zyra-873d8.appspot.com/o/Image.png?alt=media&token=fe7e6fb0-4f33-4417-846f-80e6b2cc9819'
  } = images;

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
            color: #333;
            line-height: 1.6;
        }
        .email-container {
            max-width: 600px;
            margin: 0 auto;
            background-color: #ffffff;
            border-radius: 16px;
            overflow: hidden;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
        }
        .header-image {
            width: 100%;
            max-height: 200px;
            object-fit: cover;
            object-fit: cover;
        }
        .content {
            padding: 40px 30px;
        }
        .greeting {
            font-size: 24px;
            font-weight: 600;
            color: #1d1d1f;
            margin-bottom: 20px;
            text-align: center;
        }
        .welcome-text {
            font-size: 18px;
            color: #333;
            margin-bottom: 20px;
            text-align: center;
        }
        .message {
            font-size: 16px;
            line-height: 1.6;
            color: #555;
            margin-bottom: 20px;
        }
        .content-image {
            width: 100%;
            max-width: 400px;
            margin: 20px auto;
            display: block;
            border-radius: 12px;
        }
        .button-container {
            text-align: center;
            margin: 30px 0;
        }
        .verify-button {
            display: inline-block;
            background: linear-gradient(135deg, #4a6cf7 0%, #6a11cb 100%);
            color: #ffffff;
            text-decoration: none;
            padding: 16px 40px;
            border-radius: 30px;
            font-size: 16px;
            font-weight: 600;
            box-shadow: 0 4px 12px rgba(106, 17, 203, 0.3);
            transition: all 0.3s ease;
        }
        .verify-button:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(106, 17, 203, 0.4);
        }
        .footer {
            background-color: #f8f9fa;
            padding: 30px;
            text-align: center;
            border-top: 1px solid #e5e5e7;
        }
        .footer-logo {
            width: 120px;
            margin-bottom: 20px;
        }
        .footer-text {
            font-size: 13px;
            color: #6e6e73;
            line-height: 1.6;
            margin-bottom: 10px;
        }
        .footer-link {
            color: #4a6cf7;
            text-decoration: none;
            font-weight: 500;
        }
        .conditions {
            margin-top: 30px;
            padding-top: 20px;
            border-top: 1px solid #e5e5e7;
            font-size: 12px;
            color: #86868b;
            line-height: 1.5;
        }
        @media only screen and (max-width: 600px) {
            .content {
                padding: 25px 20px;
            }
            .greeting {
                font-size: 22px;
            }
            .welcome-text {
                font-size: 16px;
            }
            .verify-button {
                padding: 14px 30px;
                font-size: 15px;
            }
        }
    </style>
</head>
<body>
    <div class="email-container">
        <!-- Banner Image -->
        <img src="https://firebasestorage.googleapis.com/v0/b/zyra-873d8.appspot.com/o/bannerzyra1.png?alt=media&token=3d88b1ea-9eb0-4de4-80f6-0266588b9043" alt="Bienvenido a Zyra" class="header-image">
        
        <div class="content">
            <h1 class="greeting">¡Bienvenido a Zyra!</h1>
            <p class="welcome-text">Gracias por registrarte en nuestra plataforma</p>
            
            <p class="message">
                Estamos emocionados de tenerte como parte de nuestra comunidad financiera. 
                Para comenzar a disfrutar de todos los beneficios, por favor verifica tu dirección de correo electrónico.
            </p>
            
            <!-- Content Image -->
            <img src="https://firebasestorage.googleapis.com/v0/b/zyra-873d8.appspot.com/o/zyramejora.png?alt=media&token=cfe01a09-0c44-46f2-a030-f57813342314" alt="Mejora tu experiencia financiera" class="content-image">
            
            <p class="message">
                Al verificar tu cuenta, podrás:
            </p>
            <ul style="margin: 20px 0; padding-left: 25px; color: #555;">
                <li style="margin-bottom: 10px;">Acceder a todas las funcionalidades de Zyra</li>
                <li style="margin-bottom: 10px;">Realizar transacciones de forma segura</li>
                <li style="margin-bottom: 10px;">Recibir actualizaciones y ofertas exclusivas</li>
                <li>Gestionar tus finanzas de manera inteligente</li>
            </ul>
            
            <div class="button-container">
                <a href="${verificationLink}" class="verify-button">Verificar mi correo</a>
            </div>
            
            <p style="font-size: 14px; color: #666; text-align: center; margin-top: 30px;">
                Si no has creado una cuenta en Zyra, puedes ignorar este mensaje.
            </p>
        </div>
        
        <div class="footer">
            <img src="https://firebasestorage.googleapis.com/v0/b/zyra-873d8.appspot.com/o/Image.png?alt=media&token=fe7e6fb0-4f33-4417-846f-80e6b2cc9819" alt="Condiciones de Uso" class="footer-logo">
            <p class="footer-text">
                Zyra - Tu billetera digital inteligente<br>
                Gestiona tu dinero de forma fácil y segura
            </p>
            <p class="footer-text" style="margin-top: 20px;">
                <a href="#" class="footer-link">Ayuda</a> | 
                <a href="#" class="footer-link">Soporte</a> | 
                <a href="#" class="footer-link">Contáctanos</a>
            </p>
            <div class="conditions">
                © ${new Date().getFullYear()} Zyra. Todos los derechos reservados.<br>
                Este es un correo automático, por favor no respondas a este mensaje.<br>
                Para más información, consulta nuestros <a href="#" style="color: #4a6cf7; text-decoration: none;">Términos de Uso</a> y 
                <a href="#" style="color: #4a6cf7; text-decoration: none;">Política de Privacidad</a>.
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
      url: 'https://zyra-873d8.web.app/email-verified',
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

    // Configuración del transporte de correo
    const transporter = nodemailer.createTransport({
      service: 'gmail',
      auth: {
        user: functions.config().gmail?.email || process.env.GMAIL_EMAIL,
        pass: functions.config().gmail?.password || process.env.GMAIL_PASSWORD,
      },
    });

    // Configuración del correo
    const mailOptions = {
      from: `"Zyra" <${functions.config().gmail?.email || process.env.GMAIL_EMAIL}>`,
      to: user.email,
      subject: '¡Bienvenido a Zyra - Verifica tu cuenta!',
      html: getVerificationEmailTemplate(link, username, {
        bannerUrl: 'https://firebasestorage.googleapis.com/v0/b/zyra-873d8.appspot.com/o/bannerzyra1.png?alt=media&token=3d88b1ea-9eb0-4de4-80f6-0266588b9043',
        contentUrl: 'https://firebasestorage.googleapis.com/v0/b/zyra-873d8.appspot.com/o/zyramejora.png?alt=media&token=cfe01a09-0c44-46f2-a030-f57813342314',
        footerUrl: 'https://firebasestorage.googleapis.com/v0/b/zyra-873d8.appspot.com/o/Image.png?alt=media&token=fe7e6fb0-4f33-4417-846f-80e6b2cc9819'
      }),
      // URLs de imágenes pasadas directamente al template
      // Configuraciones importantes para evitar spam
      headers: {
        'X-Priority': '1',
        'X-MSMail-Priority': 'High',
        'Importance': 'high',
        'List-Unsubscribe': '<mailto:soporte@zyra.com>',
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

