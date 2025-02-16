import * as crypto from "crypto";
import * as admin from "firebase-admin";
import {onRequest} from "firebase-functions/v2/https";
import {getLineConfig, getProfile, replyMessage} from "./line-api";
import {handleVisit} from "./visit-handler";

const db = admin.firestore();

function verifySignature(
  body: string,
  signature: string,
  channelSecret: string
): boolean {
  const hash = crypto
    .createHmac("SHA256", channelSecret)
    .update(body)
    .digest("base64");
  return hash === signature;
}

export const lineWebhook = onRequest(async (req, res) => {
  if (req.method !== "POST") {
    res.status(405).send("Method Not Allowed");
    return;
  }

  // shopId is passed as query parameter: /lineWebhook?shopId=xxx
  const shopId = req.query.shopId as string;
  if (!shopId) {
    res.status(400).send("Missing shopId");
    return;
  }

  try {
    const {channelSecret, channelAccessToken} = await getLineConfig(shopId);

    // Verify signature
    const signature = req.headers["x-line-signature"] as string;
    const rawBody = JSON.stringify(req.body);
    if (channelSecret && !verifySignature(rawBody, signature, channelSecret)) {
      res.status(403).send("Invalid signature");
      return;
    }

    const events = req.body.events || [];

    for (const event of events) {
      const userId = event.source?.userId;
      if (!userId) continue;

      switch (event.type) {
      case "follow":
        await handleFollow(shopId, userId, channelAccessToken, event.replyToken);
        break;
      case "message":
        await handleMessage(shopId, userId, channelAccessToken, event);
        break;
      }
    }

    res.status(200).send("OK");
  } catch (error) {
    console.error("Webhook error:", error);
    res.status(500).send("Internal Server Error");
  }
});

async function handleFollow(
  shopId: string,
  userId: string,
  accessToken: string,
  replyToken: string
) {
  const profile = await getProfile(accessToken, userId);

  const customerRef = db
    .collection("shops")
    .doc(shopId)
    .collection("customers")
    .doc(userId);

  const existing = await customerRef.get();
  if (!existing.exists) {
    await customerRef.set({
      displayName: profile.displayName,
      pictureUrl: profile.pictureUrl ?? "",
      points: 0,
      totalVisits: 0,
      lastVisitAt: null,
      totalDonation: 0,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  }

  await replyMessage(
    accessToken,
    replyToken,
    `友だち追加ありがとうございます！\n「来店」と送るとポイントがもらえます。`
  );
}

async function handleMessage(
  shopId: string,
  userId: string,
  accessToken: string,
  event: any
) {
  const messageType = event.message?.type;
  const text = event.message?.text ?? "";

  // Save message to Firestore
  const msgData: any = {
    customerId: userId,
    direction: "incoming",
    text: text,
    timestamp: admin.firestore.FieldValue.serverTimestamp(),
  };

  if (messageType === "image") {
    msgData.text = "[画像]";
    msgData.imageUrl = event.message?.contentProvider?.originalContentUrl ?? null;
  }

  await db.collection("shops").doc(shopId).collection("messages").add(msgData);

  // Check for visit keyword
  if (text.trim() === "来店") {
    await handleVisit(shopId, userId, event.replyToken, accessToken);
    return;
  }

  // Check for donation keyword
  if (text.trim() === "応援" || text.trim() === "投げ銭") {
    await sendDonationOptions(shopId, userId, accessToken, event.replyToken);
    return;
  }
}

async function sendDonationOptions(
  shopId: string,
  userId: string,
  accessToken: string,
  replyToken: string
) {
  // For MVP: send text with Stripe Payment Links
  // In production, these would be actual Stripe Payment Links
  const shopDoc = await db.collection("shops").doc(shopId).get();
  const shopName = shopDoc.data()?.name ?? "お店";

  await replyMessage(
    accessToken,
    replyToken,
    `${shopName}を応援してくれるんですか？ありがとうございます！\n\n` +
    "金額を選んでください：\n" +
    "・500円 → 「応援500」と送信\n" +
    "・1,000円 → 「応援1000」と送信\n" +
    "・3,000円 → 「応援3000」と送信\n\n" +
    "※決済リンクをお送りします"
  );
}
