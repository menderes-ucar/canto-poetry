/// Basit uygunsuz içerik filtresi (istemci tarafı, kullanıcıya anında geri bildirim için).
///
/// Gerçek güvenlik sunucuda: aynı mantık `firebase/functions/src/moderation.ts` içinde de
/// çalışır ve eşleşen içeriği siler. İki liste aynı tutulmalıdır.
///
/// ÖNEMLİ: Aşağıdaki liste bilerek KISA bir başlangıçtır (yalnızca Türkçe ve İngilizce,
/// en yaygın küfürler). Yayından önce kendi moderasyon ekibinle / hazır bir kelime listesiyle
/// tüm diller için genişlet. Şiir bağlamında yanlış pozitifleri azaltmak için yalnızca TAM KELİME
/// eşleşir ("Scunthorpe sorunu" olmasın diye alt dizge aranmaz).
class ContentFilter {
  ContentFilter._();

  static const Set<String> blockedWords = {
    // tr
    'amk', 'aq', 'orospu', 'orospu çocuğu', 'piç', 'siktir', 'sikik', 'yarrak', 'amına',
    'göt', 'gotveren', 'ibne', 'puşt', 'şerefsiz', 'kahpe',
    // en
    'fuck', 'fucking', 'shit', 'bitch', 'asshole', 'bastard', 'cunt', 'dick', 'nigger',
    'faggot', 'whore', 'slut',
  };

  static final RegExp _split = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

  static final Set<String> _normalizedBlocked =
      blockedWords.map(_normalize).toSet();

  /// Metin uygunsuz bir kelime içeriyorsa true.
  static bool isInappropriate(String text) {
    final normalized = _normalize(text);
    if (normalized.isEmpty) return false;

    final words = normalized.split(_split).where((w) => w.isNotEmpty).toList();
    final wordSet = words.toSet();

    for (final bad in _normalizedBlocked) {
      if (bad.contains(' ')) {
        // Çok kelimeli ifadeler: boşluklarla çevrili alt dizge olarak ara.
        if (' ${words.join(' ')} '.contains(' $bad ')) return true;
      } else if (wordSet.contains(bad)) {
        return true;
      }
    }
    return false;
  }

  /// Küçük harfe çevirir; Türkçe İ/I farkını ve "leetspeak" benzeri basit gizlemeleri sadeleştirir.
  static String _normalize(String s) {
    var t = s
        .replaceAll('İ', 'i')
        .replaceAll('I', 'ı')
        .toLowerCase()
        .replaceAll('ı', 'i'); // "AMK" / "amk" / "Amk" hepsi aynı olsun
    const leet = {'0': 'o', '1': 'i', '3': 'e', '4': 'a', '5': 's', '@': 'a', r'$': 's'};
    leet.forEach((k, v) => t = t.replaceAll(k, v));
    return t;
  }
}
