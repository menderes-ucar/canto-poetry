import { initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { FieldValue, Timestamp, getFirestore } from "firebase-admin/firestore";
import { getMessaging } from "firebase-admin/messaging";
import { getStorage } from "firebase-admin/storage";
import { setGlobalOptions } from "firebase-functions/v2";
import {
  onDocumentCreated,
  onDocumentDeleted,
  onDocumentWritten,
} from "firebase-functions/v2/firestore";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import { onSchedule } from "firebase-functions/v2/scheduler";

import { LANGS, fill, strings } from "./i18n";
import { isInappropriate } from "./moderation";
import { addInboxItem, pushToUser } from "./push";

initializeApp();
// lib/core/config/app_config.dart içindeki functionsRegion ile aynı olmalı.
setGlobalOptions({ region: "europe-west1", maxInstances: 10 });

const db = getFirestore();
const DAY = 24 * 60 * 60 * 1000;

async function userLang(uid: string): Promise<string> {
  const snap = await db.collection("users").doc(uid).get();
  return (snap.get("lang") as string | undefined) ?? "en";
}

// ---------------------------------------------------------------------------
// Şiirler
// ---------------------------------------------------------------------------

export const onPoemCreatedFirestore = onDocumentCreated("poems/{poemId}", async (event) => {
  const authorId = event.data?.get("authorId") as string | undefined;
  if (!authorId) return;

  // İstemci filtresi atlatılmış olabilir: uygunsuz içeriği sunucuda sil.
  const text = `${event.data?.get("title") ?? ""} ${event.data?.get("content") ?? ""}`;
  await db.collection("users").doc(authorId).update({ poemCount: FieldValue.increment(1) });
  if (isInappropriate(text)) {
    // Önce sayacı artırdık; silme onPoemDeleted'ı tetikleyip tekrar düşürür → net etki sıfır.
    await db.recursiveDelete(db.collection("poems").doc(event.params.poemId));
  }
});

export const onPoemDeletedFirestore = onDocumentDeleted("poems/{poemId}", async (event) => {
  const data = event.data?.data();
  if (!data) return;
  const authorId = data.authorId as string;
  const likes = (data.likesCount as number | undefined) ?? 0;

  const userRef = db.collection("users").doc(authorId);
  if ((await userRef.get()).exists) {
    await userRef.update({
      poemCount: FieldValue.increment(-1),
      totalLikes: FieldValue.increment(-likes),
    });
  }
  // Alt koleksiyonlar (yorumlar, tepkiler) kendiliğinden silinmez.
  await db.recursiveDelete(db.collection("poems").doc(event.params.poemId));
  // Şiire ait görseller.
  await getStorage()
    .bucket()
    .deleteFiles({ prefix: `poems/${authorId}/${event.params.poemId}/` });
});

// ---------------------------------------------------------------------------
// Beğeni / beğenmeme
// ---------------------------------------------------------------------------

export const onReactionWrittenFirestore = onDocumentWritten(
  "poems/{poemId}/reactions/{uid}",
  async (event) => {
    const before = (event.data?.before.get("value") as number | undefined) ?? 0;
    const after = (event.data?.after.get("value") as number | undefined) ?? 0;
    if (before === after) return;

    const poemRef = db.collection("poems").doc(event.params.poemId);
    const poem = await poemRef.get();
    if (!poem.exists) return; // şiir silinirken tetiklenen tepki silmelerini yoksay

    const likeDelta = (after === 1 ? 1 : 0) - (before === 1 ? 1 : 0);
    const dislikeDelta = (after === -1 ? 1 : 0) - (before === -1 ? 1 : 0);

    await poemRef.update({
      likesCount: FieldValue.increment(likeDelta),
      dislikesCount: FieldValue.increment(dislikeDelta),
    });

    const authorId = poem.get("authorId") as string;
    if (likeDelta !== 0) {
      await db
        .collection("users")
        .doc(authorId)
        .update({ totalLikes: FieldValue.increment(likeDelta) });
    }

    // Yeni beğeni → yazara bildirim (kendi şiirini beğenmek hariç).
    const liker = event.params.uid;
    if (after === 1 && before !== 1 && liker !== authorId) {
      const likerDoc = await db.collection("users").doc(liker).get();
      const name = (likerDoc.get("nickname") as string | undefined) ?? "?";
      const s = strings(await userLang(authorId));
      const title = fill(s.like, { name });
      const poemTitle = (poem.get("title") as string | undefined) ?? "";
      await Promise.all([
        addInboxItem(authorId, {
          type: "like",
          title,
          body: poemTitle,
          poemId: poem.id,
        }),
        pushToUser(authorId, {
          title,
          body: poemTitle,
          data: { type: "like", poemId: poem.id },
        }),
      ]);
    }
  },
);

// ---------------------------------------------------------------------------
// Yorumlar
// ---------------------------------------------------------------------------

export const onCommentCreatedFirestore = onDocumentCreated(
  "poems/{poemId}/comments/{commentId}",
  async (event) => {
    const poemRef = db.collection("poems").doc(event.params.poemId);
    const poem = await poemRef.get();
    if (!poem.exists) return;

    await poemRef.update({ commentsCount: FieldValue.increment(1) });

    if (isInappropriate((event.data?.get("text") as string | undefined) ?? "")) {
      // Silme onCommentDeleted'ı tetikleyip sayacı geri düşürür → net etki sıfır; bildirim gitmez.
      await event.data?.ref.delete();
      return;
    }

    const authorId = poem.get("authorId") as string;
    const commenterId = event.data?.get("authorId") as string;
    if (commenterId === authorId) return;

    const name = (event.data?.get("authorNickname") as string | undefined) ?? "?";
    const text = ((event.data?.get("text") as string | undefined) ?? "").slice(0, 120);
    const s = strings(await userLang(authorId));
    const title = fill(s.comment, { name });
    await Promise.all([
      addInboxItem(authorId, { type: "comment", title, body: text, poemId: poem.id }),
      pushToUser(authorId, {
        title,
        body: text,
        data: { type: "comment", poemId: poem.id },
      }),
    ]);
  },
);

export const onCommentDeletedFirestore = onDocumentDeleted(
  "poems/{poemId}/comments/{commentId}",
  async (event) => {
    const poemRef = db.collection("poems").doc(event.params.poemId);
    if (!(await poemRef.get()).exists) return;
    await poemRef.update({ commentsCount: FieldValue.increment(-1) });
  },
);

// ---------------------------------------------------------------------------
// Mesajlaşma
// ---------------------------------------------------------------------------

export const onMessageCreatedFirestore = onDocumentCreated(
  "conversations/{cid}/messages/{mid}",
  async (event) => {
    const senderId = event.data?.get("senderId") as string;
    const text = (event.data?.get("text") as string | undefined) ?? "";

    if (isInappropriate(text)) {
      await event.data?.ref.delete();
      return;
    }

    const convRef = db.collection("conversations").doc(event.params.cid);
    const conv = await convRef.get();
    if (!conv.exists) return;

    const participants = conv.get("participants") as string[];
    const recipient = participants.find((p) => p !== senderId);
    if (!recipient) return;

    await convRef.update({
      lastMessage: text.slice(0, 200),
      lastMessageAt: FieldValue.serverTimestamp(),
      [`unread.${recipient}`]: FieldValue.increment(1),
    });

    const nicks = (conv.get("participantNicknames") as Record<string, string> | undefined) ?? {};
    await pushToUser(recipient, {
      title: nicks[senderId] ?? "?",
      body: text.slice(0, 120),
      data: {
        type: "message",
        conversationId: conv.id,
        otherUid: senderId,
        otherNickname: nicks[senderId] ?? "",
      },
    });
  },
);

// ---------------------------------------------------------------------------
// Zamanlanmış bildirimler (kullanıcıyı uygulamaya geri çekmek için)
// ---------------------------------------------------------------------------

/** Her akşam 18:00 (İstanbul): her dil için son 7 günün en çok beğenilen şiiri. */
export const dailyPoem = onSchedule(
  { schedule: "0 18 * * *", timeZone: "Europe/Istanbul" },
  async () => {
    const since = Timestamp.fromMillis(Date.now() - 7 * DAY);

    for (const lang of LANGS) {
      let pick = (
        await db
          .collection("poems")
          .where("language", "==", lang)
          .where("createdAt", ">=", since)
          .orderBy("createdAt", "desc")
          .limit(50)
          .get()
      ).docs.sort(
        (a, b) => ((b.get("likesCount") as number) ?? 0) - ((a.get("likesCount") as number) ?? 0),
      )[0];

      if (!pick) {
        // Son 7 günde şiir yoksa o dildeki tüm zamanların en iyisi.
        pick = (
          await db
            .collection("poems")
            .where("language", "==", lang)
            .orderBy("likesCount", "desc")
            .limit(1)
            .get()
        ).docs[0];
      }
      if (!pick) continue;

      await getMessaging().send({
        topic: `daily_${lang}`,
        notification: {
          title: strings(lang).daily,
          body: `${pick.get("title")} — ${pick.get("authorNickname")}`,
        },
        data: { type: "daily", poemId: pick.id },
        android: { priority: "high", notification: { channelId: "siirhane_default" } },
        apns: { payload: { aps: { sound: "default" } } },
      });
    }
  },
);

/**
 * Her gün 12:00 (İstanbul): 3–30 gündür uygulamaya girmeyen kullanıcılara
 * hatırlatma. Aynı kullanıcıya en fazla haftada bir gönderilir.
 */
export const reEngageUsers = onSchedule(
  { schedule: "0 12 * * *", timeZone: "Europe/Istanbul", timeoutSeconds: 540 },
  async () => {
    const now = Date.now();
    const inactiveSince = Timestamp.fromMillis(now - 3 * DAY);
    const tooOld = now - 30 * DAY;
    const lastEngageLimit = now - 7 * DAY;

    const snap = await db
      .collection("users")
      .where("lastActiveAt", "<", inactiveSince)
      .orderBy("lastActiveAt", "desc")
      .limit(300)
      .get();

    const variant = Math.floor(now / DAY);
    for (const doc of snap.docs) {
      const lastActive = (doc.get("lastActiveAt") as Timestamp | undefined)?.toMillis() ?? 0;
      const lastEngage = (doc.get("lastEngageAt") as Timestamp | undefined)?.toMillis() ?? 0;
      if (lastActive < tooOld || lastEngage > lastEngageLimit) continue;
      if (doc.get("notificationsEnabled") === false || doc.get("isBanned") === true) continue;

      const options = strings(doc.get("lang") as string | undefined).engage;
      const [title, body] = options[variant % options.length];

      await pushToUser(doc.id, { title, body, data: { type: "engage" } });
      await addInboxItem(doc.id, { type: "engage", title, body });
      await doc.ref.update({ lastEngageAt: FieldValue.serverTimestamp() });
    }
  },
);

// ---------------------------------------------------------------------------
// Yönetim ve hesap işlemleri (callable)
// ---------------------------------------------------------------------------

export const setUserBanned = onCall(async (request) => {
  if (request.auth?.token.admin !== true) {
    throw new HttpsError("permission-denied", "Admin only");
  }
  const uid = request.data?.uid as string | undefined;
  const banned = request.data?.banned === true;
  if (!uid) throw new HttpsError("invalid-argument", "uid required");
  if (uid === request.auth.uid) throw new HttpsError("failed-precondition", "Cannot ban yourself");

  await db.collection("users").doc(uid).update({ isBanned: banned });
  await getAuth().updateUser(uid, { disabled: banned });
  if (banned) await getAuth().revokeRefreshTokens(uid);
});

export const deleteMyAccount = onCall({ timeoutSeconds: 300 }, async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "Sign in required");

  // 1) Kullanıcının şiirleri (alt koleksiyonlarıyla). onPoemDeleted sayaçları düzeltir.
  const poems = await db.collection("poems").where("authorId", "==", uid).get();
  for (const p of poems.docs) await db.recursiveDelete(p.ref);

  // 2) Başkalarının şiirlerine yazdığı yorumlar.
  const comments = await db.collectionGroup("comments").where("authorId", "==", uid).get();
  for (const c of comments.docs) await c.ref.delete();

  // 3) Sohbetler.
  const convs = await db.collection("conversations").where("participants", "array-contains", uid).get();
  for (const c of convs.docs) await db.recursiveDelete(c.ref);

  // 4) Takma ad rezervasyonu, kullanıcı belgesi (private/tokens/notifications dahil), Auth hesabı.
  const nickLower = (await db.collection("users").doc(uid).get()).get("nicknameLower") as
    | string
    | undefined;
  if (nickLower) await db.collection("nicknames").doc(nickLower).delete();
  await db.recursiveDelete(db.collection("users").doc(uid));
  await getAuth().deleteUser(uid);
});
