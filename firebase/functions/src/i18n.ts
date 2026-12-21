/** Sunucu tarafı bildirim metinleri. Anahtarlar uygulamadaki dil kodlarıyla aynıdır. */
export type Lang =
  | "tr" | "en" | "fr" | "it" | "de" | "ru" | "ar"
  | "el" | "pt" | "es" | "th" | "zh" | "ko";

interface Strings {
  like: string;        // {name}
  comment: string;     // {name}
  daily: string;
  engage: [string, string][]; // [başlık, gövde] — dönüşümlü seçilir
}

const S: Record<Lang, Strings> = {
  tr: {
    like: "{name} şiirini beğendi ❤️",
    comment: "{name} şiirine yorum yaptı 💬",
    daily: "Günün şiiri ✨",
    engage: [
      ["Şiirler seni bekliyor 📖", "Bugün topluluğun en çok beğenilen dizelerine göz at."],
      ["Bir dize yazmaya ne dersin? ✍️", "İçinden geçenleri şiire dök, okurların seni bulsun."],
      ["Yeni sesler keşfet 🎧", "Sen yokken yeni şiirler paylaşıldı."],
    ],
  },
  en: {
    like: "{name} liked your poem ❤️",
    comment: "{name} commented on your poem 💬",
    daily: "Poem of the day ✨",
    engage: [
      ["Poems are waiting for you 📖", "Check out today's most loved verses."],
      ["How about writing a verse? ✍️", "Turn your feelings into a poem and let readers find you."],
      ["Discover new voices 🎧", "New poems were shared while you were away."],
    ],
  },
  fr: {
    like: "{name} a aimé votre poème ❤️",
    comment: "{name} a commenté votre poème 💬",
    daily: "Poème du jour ✨",
    engage: [
      ["Les poèmes vous attendent 📖", "Découvrez les vers les plus aimés du jour."],
      ["Et si vous écriviez un vers ? ✍️", "Mettez vos émotions en poème et laissez les lecteurs vous trouver."],
      ["Découvrez de nouvelles voix 🎧", "De nouveaux poèmes ont été partagés en votre absence."],
    ],
  },
  it: {
    like: "A {name} è piaciuta la tua poesia ❤️",
    comment: "{name} ha commentato la tua poesia 💬",
    daily: "Poesia del giorno ✨",
    engage: [
      ["Le poesie ti aspettano 📖", "Scopri i versi più amati di oggi."],
      ["Che ne dici di scrivere un verso? ✍️", "Trasforma le tue emozioni in poesia e fatti trovare dai lettori."],
      ["Scopri nuove voci 🎧", "Sono state condivise nuove poesie mentre eri via."],
    ],
  },
  de: {
    like: "{name} gefällt dein Gedicht ❤️",
    comment: "{name} hat dein Gedicht kommentiert 💬",
    daily: "Gedicht des Tages ✨",
    engage: [
      ["Gedichte warten auf dich 📖", "Entdecke die beliebtesten Verse von heute."],
      ["Wie wäre es mit einem Vers? ✍️", "Verwandle deine Gefühle in ein Gedicht und lass Leser dich finden."],
      ["Entdecke neue Stimmen 🎧", "Während du weg warst, wurden neue Gedichte geteilt."],
    ],
  },
  ru: {
    like: "{name} понравился ваш стих ❤️",
    comment: "{name} прокомментировал(а) ваш стих 💬",
    daily: "Стих дня ✨",
    engage: [
      ["Стихи ждут вас 📖", "Загляните в самые любимые строки сегодняшнего дня."],
      ["Может, напишете строчку? ✍️", "Превратите чувства в стихи, и читатели вас найдут."],
      ["Откройте новые голоса 🎧", "Пока вас не было, появились новые стихи."],
    ],
  },
  ar: {
    like: "أعجبت قصيدتك {name} ❤️",
    comment: "علّق {name} على قصيدتك 💬",
    daily: "قصيدة اليوم ✨",
    engage: [
      ["القصائد في انتظارك 📖", "تصفّح أحبّ الأبيات إلى القرّاء اليوم."],
      ["ما رأيك أن تكتب بيتًا؟ ✍️", "حوّل مشاعرك إلى قصيدة ودع القرّاء يجدونك."],
      ["اكتشف أصواتًا جديدة 🎧", "نُشرت قصائد جديدة أثناء غيابك."],
    ],
  },
  el: {
    like: "Στον/στη {name} άρεσε το ποίημά σου ❤️",
    comment: "Ο/η {name} σχολίασε το ποίημά σου 💬",
    daily: "Ποίημα της ημέρας ✨",
    engage: [
      ["Τα ποιήματα σε περιμένουν 📖", "Δες τους πιο αγαπημένους στίχους της ημέρας."],
      ["Τι θα έλεγες για έναν στίχο; ✍️", "Κάνε τα συναισθήματά σου ποίημα και άφησε τους αναγνώστες να σε βρουν."],
      ["Ανακάλυψε νέες φωνές 🎧", "Μοιράστηκαν νέα ποιήματα όσο έλειπες."],
    ],
  },
  pt: {
    like: "{name} gostou do seu poema ❤️",
    comment: "{name} comentou o seu poema 💬",
    daily: "Poema do dia ✨",
    engage: [
      ["Os poemas esperam por si 📖", "Veja os versos mais amados de hoje."],
      ["Que tal escrever um verso? ✍️", "Transforme os seus sentimentos em poema e deixe os leitores encontrá-lo."],
      ["Descubra novas vozes 🎧", "Foram partilhados novos poemas enquanto esteve fora."],
    ],
  },
  es: {
    like: "A {name} le gustó tu poema ❤️",
    comment: "{name} comentó tu poema 💬",
    daily: "Poema del día ✨",
    engage: [
      ["Los poemas te esperan 📖", "Descubre los versos más queridos de hoy."],
      ["¿Qué tal escribir un verso? ✍️", "Convierte tus sentimientos en poema y deja que los lectores te encuentren."],
      ["Descubre nuevas voces 🎧", "Se compartieron nuevos poemas mientras no estabas."],
    ],
  },
  th: {
    like: "{name} ถูกใจบทกวีของคุณ ❤️",
    comment: "{name} แสดงความคิดเห็นในบทกวีของคุณ 💬",
    daily: "บทกวีประจำวัน ✨",
    engage: [
      ["บทกวีกำลังรอคุณอยู่ 📖", "ลองอ่านบทกวีที่คนรักมากที่สุดวันนี้"],
      ["ลองเขียนสักบทไหม? ✍️", "เปลี่ยนความรู้สึกให้เป็นบทกวีแล้วให้ผู้อ่านได้พบคุณ"],
      ["ค้นพบเสียงใหม่ ๆ 🎧", "มีบทกวีใหม่ถูกแบ่งปันระหว่างที่คุณไม่อยู่"],
    ],
  },
  zh: {
    like: "{name} 喜欢了你的诗 ❤️",
    comment: "{name} 评论了你的诗 💬",
    daily: "每日一诗 ✨",
    engage: [
      ["诗歌在等你 📖", "来看看今天最受喜爱的诗句。"],
      ["写一句诗吧？✍️", "把心情写成诗，让读者遇见你。"],
      ["发现新的声音 🎧", "你不在的时候，有新的诗发布了。"],
    ],
  },
  ko: {
    like: "{name}님이 내 시를 좋아합니다 ❤️",
    comment: "{name}님이 내 시에 댓글을 남겼어요 💬",
    daily: "오늘의 시 ✨",
    engage: [
      ["시가 기다리고 있어요 📖", "오늘 가장 사랑받은 시구를 만나보세요."],
      ["한 구절 써볼까요? ✍️", "마음을 시로 옮기면 독자들이 찾아와요."],
      ["새로운 목소리를 만나보세요 🎧", "자리를 비운 사이 새 시가 올라왔어요."],
    ],
  },
};

export const LANGS = Object.keys(S) as Lang[];

export function strings(lang: string | undefined): Strings {
  return S[(lang as Lang) in S ? (lang as Lang) : "en"];
}

export function fill(template: string, vars: Record<string, string>): string {
  return Object.entries(vars).reduce((t, [k, v]) => t.replaceAll(`{${k}}`, v), template);
}
