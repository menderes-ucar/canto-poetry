/**
 * Sunucu tarafı uygunsuz içerik denetimi.
 * Mantık ve liste lib/core/utils/content_filter.dart ile AYNI tutulmalıdır.
 * Liste bilerek kısa bir başlangıçtır (tr + en); yayından önce tüm diller için genişlet.
 */
export const BLOCKED_WORDS: string[] = [
  // tr
  "amk", "aq", "orospu", "orospu çocuğu", "piç", "siktir", "sikik", "yarrak", "amına",
  "göt", "gotveren", "ibne", "puşt", "şerefsiz", "kahpe",
  // en
  "fuck", "fucking", "shit", "bitch", "asshole", "bastard", "cunt", "dick", "nigger",
  "faggot", "whore", "slut",
];

const LEET: Record<string, string> = {
  "0": "o", "1": "i", "3": "e", "4": "a", "5": "s", "@": "a", $: "s",
};

function normalize(s: string): string {
  let t = s.replaceAll("İ", "i").replaceAll("I", "ı").toLowerCase().replaceAll("ı", "i");
  for (const [k, v] of Object.entries(LEET)) t = t.replaceAll(k, v);
  return t;
}

const NORMALIZED = BLOCKED_WORDS.map(normalize);

export function isInappropriate(text: string): boolean {
  const words = normalize(text)
    .split(/[^\p{L}\p{N}]+/u)
    .filter((w) => w.length > 0);
  if (words.length === 0) return false;
  const set = new Set(words);
  const joined = ` ${words.join(" ")} `;
  return NORMALIZED.some((bad) => (bad.includes(" ") ? joined.includes(` ${bad} `) : set.has(bad)));
}
