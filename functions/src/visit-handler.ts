import * as admin from "firebase-admin";
import {replyMessage} from "./line-api";

const db = admin.firestore();

export async function handleVisit(
  shopId: string,
  userId: string,
  replyToken: string,
  accessToken: string
) {
  const shopDoc = await db.collection("shops").doc(shopId).get();
  const pointsPerVisit = shopDoc.data()?.pointsPerVisit ?? 1;

  const customerRef = db
    .collection("shops")
    .doc(shopId)
    .collection("customers")
    .doc(userId);
  const customerDoc = await customerRef.get();
  const customerName = customerDoc.data()?.displayName ?? "お客様";

  // Update customer
  await customerRef.update({
    points: admin.firestore.FieldValue.increment(pointsPerVisit),
    totalVisits: admin.firestore.FieldValue.increment(1),
    lastVisitAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  // Record visit
  await db.collection("shops").doc(shopId).collection("visits").add({
    customerId: userId,
    customerName,
    pointsEarned: pointsPerVisit,
    timestamp: admin.firestore.FieldValue.serverTimestamp(),
  });

  // Get updated points
  const updated = await customerRef.get();
  const newPoints = updated.data()?.points ?? pointsPerVisit;

  await replyMessage(
    accessToken,
    replyToken,
    `ご来店ありがとうございます！\n${pointsPerVisit}ポイント獲得！\n現在のポイント: ${newPoints}pt`
  );
}
