import { getFirestore, FieldValue } from "firebase-admin/firestore";
import { getMessaging } from "firebase-admin/messaging";

const CHANNEL_ID = "siirhane_default"; // lib/core/config/app_config.dart ile aynı olmalı

export interface PushPayload {
  title: string;
  body: string;
  data?: Record<string, string>;
}

/**
 * Kullanıcının tüm cihazlarına bildirim gönderir ve geçersiz token'ları temizler.
 * Kullanıcı bildirimleri kapattıysa hiçbir şey göndermez.
 */
export async function pushToUser(uid: string, payload: PushPayload): Promise<void> {
  const db = getFirestore();
  const user = await db.collection("users").doc(uid).get();
  if (!user.exists || user.get("notificationsEnabled") === false || user.get("isBanned") === true) {
    return;
  }

  const tokenSnap = await db.collection("users").doc(uid).collection("tokens").get();
  const tokens = tokenSnap.docs.map((d) => d.id);
  if (tokens.length === 0) return;

  const res = await getMessaging().sendEachForMulticast({
    tokens,
    notification: { title: payload.title, body: payload.body },
    data: payload.data ?? {},
    android: { priority: "high", notification: { channelId: CHANNEL_ID } },
    apns: { payload: { aps: { sound: "default" } } },
  });

  const dead: string[] = [];
  res.responses.forEach((r, i) => {
    const code = r.error?.code;
    if (
      code === "messaging/registration-token-not-registered" ||
      code === "messaging/invalid-registration-token"
    ) {
      dead.push(tokens[i]);
    }
  });
  if (dead.length > 0) {
    const batch = db.batch();
    dead.forEach((t) =>
      batch.delete(db.collection("users").doc(uid).collection("tokens").doc(t)),
    );
    await batch.commit();
  }
}

/** Uygulama içi bildirim kutusuna kayıt ekler. */
export async function addInboxItem(
  uid: string,
  item: {
    type: string;
    title: string;
    body?: string;
    poemId?: string;
    conversationId?: string;
  },
): Promise<void> {
  await getFirestore()
    .collection("users")
    .doc(uid)
    .collection("notifications")
    .add({
      ...item,
      body: item.body ?? "",
      read: false,
      createdAt: FieldValue.serverTimestamp(),
    });
}
