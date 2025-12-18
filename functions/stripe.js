const functions = require('firebase-functions');
const admin = require('firebase-admin');
const Stripe = require('stripe');

// Inicializar Stripe con la Secret Key
const stripe = Stripe(process.env.STRIPE_SECRET_KEY || 'sk_test_51Sf91pIoLUfTHis8StlANZJFdGi95YgVcIHbjPJKSBHG0EXkwCFnRegvemY4Hk6qE5bo40yPOudIDwAAkizux89Q00xcz9njl6');

/**
 * Crear Payment Intent para suscripción Premium
 * Endpoint: createPaymentIntent
 */
exports.createPaymentIntent = functions.https.onCall(async (data, context) => {
  // Verificar autenticación
  if (!context.auth) {
    throw new functions.https.HttpsError(
      'unauthenticated',
      'Usuario debe estar autenticado'
    );
  }

  const { amount, currency = 'usd' } = data;
  const userId = context.auth.uid;

  try {
    console.log(`💰 [Stripe] Creando Payment Intent para usuario: ${userId}`);

    // Obtener o crear cliente de Stripe
    const db = admin.firestore();
    const userDoc = await db.collection('users').doc(userId).get();
    let customerId = userDoc.data()?.stripeCustomerId;

    if (!customerId) {
      // Crear nuevo cliente en Stripe
      const customer = await stripe.customers.create({
        metadata: {
          firebaseUID: userId,
        },
      });
      customerId = customer.id;

      // Guardar customer ID en Firestore
      await db.collection('users').doc(userId).update({
        stripeCustomerId: customerId,
      });

      console.log(`👤 [Stripe] Cliente creado: ${customerId}`);
    }

    // Crear Payment Intent
    const paymentIntent = await stripe.paymentIntents.create({
      amount: amount || 999, // $9.99 en centavos
      currency: currency,
      customer: customerId,
      automatic_payment_methods: {
        enabled: true,
      },
      metadata: {
        userId: userId,
        type: 'premium_subscription',
      },
    });

    console.log(`✅ [Stripe] Payment Intent creado: ${paymentIntent.id}`);

    return {
      clientSecret: paymentIntent.client_secret,
      customerId: customerId,
    };
  } catch (error) {
    console.error('❌ [Stripe] Error creando Payment Intent:', error);
    throw new functions.https.HttpsError(
      'internal',
      `Error al crear Payment Intent: ${error.message}`
    );
  }
});

/**
 * Crear suscripción Premium después del pago exitoso
 * Endpoint: createPremiumSubscription
 */
exports.createPremiumSubscription = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      'unauthenticated',
      'Usuario debe estar autenticado'
    );
  }

  const { paymentIntentId } = data;
  const userId = context.auth.uid;

  try {
    console.log(`💎 [Stripe] Creando suscripción Premium para usuario: ${userId}`);

    // Verificar que el pago fue exitoso
    const paymentIntent = await stripe.paymentIntents.retrieve(paymentIntentId);

    if (paymentIntent.status !== 'succeeded') {
      throw new functions.https.HttpsError(
        'failed-precondition',
        'El pago no fue exitoso'
      );
    }

    const db = admin.firestore();

    // Buscar suscripción existente
    const subscriptionsRef = db.collection('subscriptions');
    const existingSubscription = await subscriptionsRef
      .where('userId', '==', userId)
      .limit(1)
      .get();

    const now = admin.firestore.Timestamp.now();
    const oneMonthLater = new Date();
    oneMonthLater.setMonth(oneMonthLater.getMonth() + 1);

    const subscriptionData = {
      userId: userId,
      plan: 'premium',
      status: 'active',
      stripeCustomerId: paymentIntent.customer,
      stripePaymentIntentId: paymentIntentId,
      currentPeriodStart: now,
      currentPeriodEnd: admin.firestore.Timestamp.fromDate(oneMonthLater),
      cancelAtPeriodEnd: false,
      updatedAt: now,
    };

    if (!existingSubscription.empty) {
      // Actualizar suscripción existente
      const docId = existingSubscription.docs[0].id;
      await subscriptionsRef.doc(docId).update(subscriptionData);
      console.log(`✅ [Stripe] Suscripción actualizada: ${docId}`);
    } else {
      // Crear nueva suscripción
      subscriptionData.createdAt = now;
      const newDoc = await subscriptionsRef.add(subscriptionData);
      console.log(`✅ [Stripe] Suscripción creada: ${newDoc.id}`);
    }

    return {
      success: true,
      message: '¡Bienvenido a Premium!',
    };
  } catch (error) {
    console.error('❌ [Stripe] Error creando suscripción:', error);
    throw new functions.https.HttpsError(
      'internal',
      `Error al crear suscripción: ${error.message}`
    );
  }
});

/**
 * Webhook para eventos de Stripe
 * Endpoint: stripeWebhook
 */
exports.stripeWebhook = functions.https.onRequest(async (req, res) => {
  const sig = req.headers['stripe-signature'];
  const webhookSecret = process.env.STRIPE_WEBHOOK_SECRET;

  let event;

  try {
    event = stripe.webhooks.constructEvent(req.rawBody, sig, webhookSecret);
  } catch (err) {
    console.error('❌ [Stripe Webhook] Error verificando firma:', err.message);
    return res.status(400).send(`Webhook Error: ${err.message}`);
  }

  console.log(`📨 [Stripe Webhook] Evento recibido: ${event.type}`);

  // Manejar diferentes tipos de eventos
  switch (event.type) {
    case 'payment_intent.succeeded':
      const paymentIntent = event.data.object;
      console.log(`✅ [Stripe Webhook] Pago exitoso: ${paymentIntent.id}`);
      // Aquí podrías actualizar la suscripción automáticamente
      break;

    case 'payment_intent.payment_failed':
      const failedPayment = event.data.object;
      console.log(`❌ [Stripe Webhook] Pago fallido: ${failedPayment.id}`);
      break;

    case 'customer.subscription.deleted':
      const deletedSubscription = event.data.object;
      console.log(`🗑️ [Stripe Webhook] Suscripción cancelada: ${deletedSubscription.id}`);
      // Actualizar estado en Firestore
      break;

    default:
      console.log(`ℹ️ [Stripe Webhook] Evento no manejado: ${event.type}`);
  }

  res.json({ received: true });
});

/**
 * Cancelar suscripción Premium
 * Endpoint: cancelPremiumSubscription
 */
exports.cancelPremiumSubscription = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      'unauthenticated',
      'Usuario debe estar autenticado'
    );
  }

  const userId = context.auth.uid;

  try {
    console.log(`❌ [Stripe] Cancelando suscripción para usuario: ${userId}`);

    const db = admin.firestore();
    const subscriptionsRef = db.collection('subscriptions');
    const subscription = await subscriptionsRef
      .where('userId', '==', userId)
      .limit(1)
      .get();

    if (subscription.empty) {
      throw new functions.https.HttpsError(
        'not-found',
        'No se encontró suscripción'
      );
    }

    const docId = subscription.docs[0].id;
    const subscriptionData = subscription.docs[0].data();

    // Si hay suscripción de Stripe, cancelarla
    if (subscriptionData.stripeSubscriptionId) {
      await stripe.subscriptions.cancel(subscriptionData.stripeSubscriptionId);
    }

    // Actualizar en Firestore
    await subscriptionsRef.doc(docId).update({
      plan: 'free',
      status: 'canceled',
      cancelAtPeriodEnd: true,
      updatedAt: admin.firestore.Timestamp.now(),
    });

    console.log(`✅ [Stripe] Suscripción cancelada: ${docId}`);

    return {
      success: true,
      message: 'Suscripción cancelada',
    };
  } catch (error) {
    console.error('❌ [Stripe] Error cancelando suscripción:', error);
    throw new functions.https.HttpsError(
      'internal',
      `Error al cancelar suscripción: ${error.message}`
    );
  }
});
