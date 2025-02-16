import * as admin from "firebase-admin";
import {onRequest} from "firebase-functions/v2/https";
import {pushMessage} from "./line-api";
import Stripe from "stripe";

const db = admin.firestore();

export const stripeWebhook = onRequest(async (req, res) => {
  if (req.method !== "POST") {
    res.status(405).send("Method Not Allowed");
    return;
  }

  // In production, verify Stripe signature
  // const sig = req.headers['stripe-signature'];
  // const event = stripe.webhooks.constructEvent(req.rawBody, sig, webhookSecret);

  try {
    const event = req.body;

    if (event.type === "checkout.session.completed") {
      const session = event.data.object as Stripe.Checkout.Session;
      const metadata = session.metadata || {};
      const shopId = metadata.shopId;
      const customerId = metadata.customerId;
      const amount = session.amount_total ? session.amount_total / 100 : 0;

      if (!shopId || !customerId) {
        res.status(400).send("Missing metadata");
        return;
      }

      // Record donation
      const customerDoc = await db
        .collection("shops")
        .doc(shopId)
        .collection("customers")
        .doc(customerId)
        .get();
      const customerName = customerDoc.data()?.displayName ?? "お客様";

      await db.collection("shops").doc(shopId).collection("donations").add({
        customerId,
        customerName,
        amount,
        stripeSessionId: session.id,
        timestamp: admin.firestore.FieldValue.serverTimestamp(),
      });

      // Update customer total
      await db
        .collection("shops")
        .doc(shopId)
        .collection("customers")
        .doc(customerId)
        .update({
          totalDonation: admin.firestore.FieldValue.increment(amount),
        });

      // Send thank you message
      const shopDoc = await db.collection("shops").doc(shopId).get();
      const accessToken = shopDoc.data()?.lineAccessToken;
      if (accessToken) {
        await pushMessage(
          accessToken,
          customerId,
          `${amount}円のご支援ありがとうございます！\nこれからも頑張ります！`
        );
      }
    }

    res.status(200).send("OK");
  } catch (error) {
    console.error("Stripe webhook error:", error);
    res.status(500).send("Internal Server Error");
  }
});
