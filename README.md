# Şiirhane (çalışma adı)

Kullanıcıların şiir paylaştığı, beğenip yorumladığı, birbirine mesaj attığı Flutter + Firebase mobil uygulaması.
Uygulama adı geçicidir: değiştirmek için bkz. `docs/01_KURULUM.md` → "Uygulama adını değiştirme".

## Özellikler

| Alan | Neler var |
|---|---|
| Üyelik | E-posta + şifre, takma ad (benzersiz), ad, soyad, şifre sıfırlama, hesap silme |
| Giriş öncesi | Dil ve tema seçimi (hoş geldin, giriş ve kayıt ekranlarında) |
| Şiirler | Yazma (başlık, konu, dil), "sadece şiir" uyarısı, beğeni / beğenmeme, yorum |
| Keşif | Yeni / İlk 25 (en çok beğenilen), dile göre ve konuya göre filtre (birlikte de çalışır) |
| Paylaşma | Görsel (PNG) veya PDF olarak paylaşma |
| Mesajlaşma | Takma adla kullanıcı arama, birebir sohbet, okunmamış rozeti |
| Profil | İstatistikler, kullanıcının şiirleri, profil düzenleme |
| Ayarlar | 13 dil, 3 tema (Süt / Neon / Siyah), bildirim anahtarı, gizlilik, destek, hesabı sil |
| Admin | Şikayetleri görme, içeriği silme / reddetme, kullanıcı engelleme / engel kaldırma |
| Bildirimler | Mesaj, beğeni, yorum anlık bildirimi; günün şiiri; uygulamaya geri çağıran hatırlatmalar; uygulama içi bildirim kutusu |

Diller: Türkçe, English, Français, Italiano, Deutsch, Русский, العربية (sağdan sola), Ελληνικά, Português, Español, ไทย, 中文, 한국어.

## Mimari (Clean Architecture)

```
lib/
  core/            ortak: tema, yerelleştirme, widget'lar, servisler, router, hata türleri
  features/<özellik>/
    domain/        entity + repository ARAYÜZÜ + use case   (Flutter/Firebase bilmez)
    data/          model + datasource + repository UYGULAMASI (Firebase burada)
    presentation/  cubit + sayfa + widget
  injection_container.dart   get_it ile tüm bağımlılıklar
firebase/
  firestore.rules, firestore.indexes.json, functions/ (TypeScript)
```

Bağımlılık yönü: `presentation → domain ← data`. UI hiçbir zaman Firebase'e doğrudan dokunmaz
(istisna: birkaç sayfa `sl<UseCase>()` ile use case çağırır). Hatalar `Either<Failure, T>` ile taşınır.

SOLID: her use case tek iş yapar (S), yeni dil/tema/özellik mevcut kodu değiştirmeden eklenir (O),
repository arayüzleri değiştirilebilir (L, D), arayüzler küçük ve özelliğe özeldir (I).

## Nereden başlamalı?

1. `docs/01_KURULUM.md` — bilgisayarı hazırla, projeyi ayağa kaldır
2. `docs/02_FIREBASE.md` — Firebase'i kur, kuralları ve fonksiyonları yayınla, admin ata
3. `docs/03_BILDIRIMLER.md` — bildirim sistemi nasıl çalışır, nasıl test edilir
4. `docs/04_YAYIN.md` — Play Store / App Store'a yayın kontrol listesi
5. `docs/05_DURUM_VE_YAPILACAKLAR.md` — **dürüst durum raporu**: neyin doğrulandığı, neyin senin yapman gerektiği
