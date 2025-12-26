const functions = require('firebase-functions');
const admin = require('firebase-admin');
const Stripe = require('stripe');
const stripe = Stripe(process.env.STRIPE_SECRET_KEY || 'sk_test_51Sf91pIoLUfTHis8StlANZJFdGi95YgVcIHbjPJKSBHG0EXkwCFnRegvemY4Hk6qE5bo40yPOudIDwAAkizux89Q00xcz9njl6');
exports.createPaymentIntent = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      'unauthenticated',
      'Usuario debe estar autenticado'
    );
  }

  const { amount, currency = 'usd' } = data;
  const userId = context.auth.uid;

  try {
    const db = admin.firestore();
    const userDoc = await db.collection('users').doc(userId).get();
    let customerId = userDoc.data()?.stripeCustomerId;

    if (!customerId) {
      const customer = await stripe.customers.create({
        metadata: {
          firebaseUID: userId,
        },
      });
      customerId = customer.id;

      await db.collection('users').doc(userId).update({
        stripeCustomerId: customerId,
      });
    }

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

    return {
      clientSecret: paymentIntent.client_secret,
      customerId: customerId,
    };
  } catch (error) {
    throw new functions.https.HttpsError(
      'internal',
      `Error al crear Payment Intent: ${error.message}`
    );
  }
});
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
    const paymentIntent = await stripe.paymentIntents.retrieve(paymentIntentId);

    if (paymentIntent.status !== 'succeeded') {
      throw new functions.https.HttpsError(
        'failed-precondition',
        'El pago no fue exitoso'
      );
    }

    const db = admin.firestore();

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
      const docId = existingSubscription.docs[0].id;
      await subscriptionsRef.doc(docId).update(subscriptionData);
    } else {
      subscriptionData.createdAt = now;
      const newDoc = await subscriptionsRef.add(subscriptionData);
    }

    return {
      success: true,
      message: '¡Bienvenido a Premium!',
    };
  } catch (error) {
    throw new functions.https.HttpsError(
      'internal',
      `Error al crear suscripción: ${error.message}`
    );
  }
});
exports.stripeWebhook = functions.https.onRequest(async (req, res) => {
  const sig = req.headers['stripe-signature'];
  const webhookSecret = process.env.STRIPE_WEBHOOK_SECRET;

  let event;

  try {
    event = stripe.webhooks.constructEvent(req.rawBody, sig, webhookSecret);
  } catch (err) {
    return res.status(400).send(`Webhook Error: ${err.message}`);
  }

  switch (event.type) {
    case 'payment_intent.succeeded':
      const paymentIntent = event.data.object;
      break;

    case 'payment_intent.payment_failed':
      const failedPayment = event.data.object;
      break;

    case 'customer.subscription.deleted':
      const deletedSubscription = event.data.object;
      break;

    default:
      break;
  }

  res.json({ received: true });
});
exports.cancelPremiumSubscription = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      'unauthenticated',
      'Usuario debe estar autenticado'
    );
  }

  const userId = context.auth.uid;

  try {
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

    if (subscriptionData.stripeSubscriptionId) {
      await stripe.subscriptions.cancel(subscriptionData.stripeSubscriptionId);
    }

    await subscriptionsRef.doc(docId).update({
      plan: 'free',
      status: 'canceled',
      cancelAtPeriodEnd: true,
      updatedAt: admin.firestore.Timestamp.now(),
    });

    return {
      success: true,
      message: 'Suscripción cancelada',
    };
  } catch (error) {
    throw new functions.https.HttpsError(
      'internal',
      `Error al cancelar suscripción: ${error.message}`
    );
  }
});
