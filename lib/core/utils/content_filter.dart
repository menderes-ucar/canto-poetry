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
    'amk', 'aq', 'orospu', 'orospu çocuğu', 'orospucocugu', 'piç', 'pic', 'siktir', 'sikik',
    'yarrak', 'yarram', 'amına', 'amina', 'amcık', 'amcik', 'göt', 'got', 'götveren', 'gotveren',
    'ibne', 'puşt', 'pust', 'şerefsiz', 'serefsiz', 'kahpe', 'dalyarak', 'pezevenk', 'sürtük',
    'surtuk', 'sikim', 'sikeyim', 'taşak', 'tasak', 'daşak', 'dasak', 'sik', 'am', 'yavşak',
    'yavsak', 'kaltak', 'haysiyetsiz', 'şrefsiz', 'gavat', 'sikiş', 'sikis', 'ananı', 'anani',
    'bacını', 'bacini', 'sülaleni', 'sulaleni', 'bok', 'boktan', 'oç', 'oc', 'mk', 'sg',
    // en
    'fuck', 'fucking', 'fucker', 'fucked', 'motherfucker', 'shit', 'shitty', 'bullshit', 'bitch',
    'bitches', 'asshole', 'arsehole', 'bastard', 'cunt', 'dick', 'cock', 'pussy', 'nigger',
    'nigga', 'faggot', 'fag', 'whore', 'slut', 'retard', 'retarded', 'twat', 'wanker', 'prick',
    'douche', 'douchebag', 'dumbass', 'jackass', 'skank', 'slag', 'bollocks', 'bugger', 'tit',
    'tits', 'boobs', 'blowjob', 'handjob', 'cum', 'jizz',
    // es
    'puta', 'puto', 'mierda', 'cabron', 'cabrón', 'pendejo', 'pendeja', 'chingar', 'chingada',
    'verga', 'cojones', 'gilipollas', 'hostia', 'zorra', 'maricon', 'maricón', 'culero',
    'culera', 'idiota', 'imbecil', 'imbécil', 'joder', 'carajo', 'pinche', 'huevon', 'huevón',
    // de
    'scheisse', 'scheiße', 'fotze', 'arschloch', 'wichser', 'hurensohn', 'ficken', 'schlampe',
    'missgeburt', 'vollidiot', 'drecksack', 'schwuchtel', 'miststück', 'verdammt', 'penner',
    // fr
    'putain', 'merde', 'connard', 'connasse', 'salope', 'enculé', 'encule', 'fils de pute',
    'nique', 'niquer', 'bite', 'couilles', 'batard', 'bâtard', 'pd', 'fdp', 'con', 'conne',
    'branleur', 'foutre', 'bordel', 'chier',
    // it
    'cazzo', 'stronzo', 'stronza', 'vaffanculo', 'puttana', 'merda', 'troia', 'figa', 'fica',
    'coglione', 'coglioni', 'bastardo', 'frocio', 'minchia',  'deficiente', 'rompicoglioni',
    // pt
    'porra', 'caralho', 'arrombado', 'buceta',  'viado', 'bicha',
    'corno', 'desgraçado', 'cacete', 'cuzao', 'cuzão', 'babaca', 'otario', 'otário',
    // ru
    'blyat', 'блять', 'blyad', 'блядь', 'suka', 'сука', 'pidor', 'пидор', 'pidoras', 'пидорас',
    'huy', 'хуй', 'hui', 'pizda', 'пизда', 'mudak', 'мудак', 'ebat', 'ебать', 'eblan', 'еблан',
    'zalupa', 'залупа', 'govno', 'говно', 'durak', 'дурак',
    // ar
    'kuss', 'kus', 'sharmouta', 'sharmuta', 'kalb', 'ibn al kalb', 'khara', 'zamel', 'manyak',
    'ahbal', 'kosomak', 'ayre', 'ibn sharmouta', 'شرموطة', 'كلب', 'خرا', 'منيك', 'عاهرة', 'قحبة',
    // nl
    'kut', 'klootzak', 'hoer', 'lul', 'tering', 'godverdomme', 'kanker', 'flikker', 'eikel',
    // pl
    'kurwa', 'chuj', 'pierdol', 'pierdolić', 'jebany', 'jebać', 'skurwysyn', 'cipa', 'dupa',
     'debil', 'ciota',
    // sv / no / da
    'fan', 'jävla', 'javla', 'fitta', 'kuk', 'knulla', 'hora', 'skit', 'faen', 'fitte', 'kusse',
    'lort', 'røvhul', 'kneppe',
    // ja
    'kuso', 'shine', 'baka', 'aho', 'yarou', 'chikusho', 'クソ', '死ね', 'バカ', 'アホ', '野郎',
    // ko
    'ssibal', 'shibal', 'sibal', 'byeongsin', 'gaesaekki', 'jot', '씨발', '시발', '병신', '개새끼',
    '좆', '꺼져',
    // zh
    'caonima', 'shabi', 'sb', 'niubi', 'jiba', 'cao', '操你妈', '傻逼', '煞笔', '滚', '鸡巴',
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