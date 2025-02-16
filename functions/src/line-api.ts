import * as admin from "firebase-admin";

const db = admin.firestore();

interface LineProfile {
  displayName: string;
  pictureUrl?: string;
}

export async function getLineConfig(shopId: string) {
  const doc = await db.collection("shops").doc(shopId).get();
  if (!doc.exists) throw new Error(`Shop ${shopId} not found`);
  const data = doc.data()!;
  return {
    channelSecret: data.lineChannelSecret as string,
    channelAccessToken: data.lineAccessToken as string,
  };
}

export async function getProfile(
  accessToken: string,
  userId: string
): Promise<LineProfile> {
  const res = await fetch(`https://api.line.me/v2/bot/profile/${userId}`, {
    headers: {Authorization: `Bearer ${accessToken}`},
  });
  if (!res.ok) {
    return {displayName: "LINE User"};
  }
  const data = await res.json();
  return {
    displayName: data.displayName ?? "LINE User",
    pictureUrl: data.pictureUrl,
  };
}

export async function replyMessage(
  accessToken: string,
  replyToken: string,
  text: string
) {
  await fetch("https://api.line.me/v2/bot/message/reply", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${accessToken}`,
    },
    body: JSON.stringify({
      replyToken,
      messages: [{type: "text", text}],
    }),
  });
}

export async function pushMessage(
  accessToken: string,
  userId: string,
  text: string
) {
  await fetch("https://api.line.me/v2/bot/message/push", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${accessToken}`,
    },
    body: JSON.stringify({
      to: userId,
      messages: [{type: "text", text}],
    }),
  });
}

export async function pushFlexMessage(
  accessToken: string,
  userId: string,
  altText: string,
  contents: object
) {
  await fetch("https://api.line.me/v2/bot/message/push", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${accessToken}`,
    },
    body: JSON.stringify({
      to: userId,
      messages: [{type: "flex", altText, contents}],
    }),
  });
}
