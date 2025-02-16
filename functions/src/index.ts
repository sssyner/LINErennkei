import * as admin from "firebase-admin";
import {onCall} from "firebase-functions/v2/https";

admin.initializeApp();

// HTTP endpoints
export {lineWebhook} from "./line-webhook";
export {stripeWebhook} from "./stripe-webhook";

// Callable functions
import {getLineConfig, pushMessage} from "./line-api";

const db = admin.firestore();

export const sendLineMessage = onCall(async (request) => {
  const {shopId, customerId, text} = request.data;
  if (!shopId || !customerId || !text) {
    throw new Error("Missing required fields");
  }

  const {channelAccessToken} = await getLineConfig(shopId);
  await pushMessage(channelAccessToken, customerId, text);
  return {success: true};
});

export const broadcastMessage = onCall(async (request) => {
  const {shopId, text} = request.data;
  if (!shopId || !text) {
    throw new Error("Missing required fields");
  }

  const {channelAccessToken} = await getLineConfig(shopId);
  const customersSnap = await db
    .collection("shops")
    .doc(shopId)
    .collection("customers")
    .get();

  const promises = customersSnap.docs.map(async (doc) => {
    try {
      await pushMessage(channelAccessToken, doc.id, text);
      // Save outgoing message
      await db
        .collection("shops")
        .doc(shopId)
        .collection("messages")
        .add({
          customerId: doc.id,
          direction: "outgoing",
          text,
          timestamp: admin.firestore.FieldValue.serverTimestamp(),
        });
    } catch (e) {
      console.error(`Failed to send to ${doc.id}:`, e);
    }
  });

  await Promise.all(promises);
  return {success: true, count: customersSnap.size};
});
