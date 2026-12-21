# 2) Firebase kurulumu

## Gerekli plan
Cloud Functions (bildirimler, sayaçlar, zamanlanmış görevler) **Blaze (kullandıkça öde)** plan ister.
Küçük kullanımda ücretsiz kotalar içinde kalınır; yine de faturalandırma uyarısı (bütçe alarmı) kur.

## Adımlar

1. https://console.firebase.google.com → **Proje ekle**.
2. **Authentication** → Başlayın → **E-posta/Şifre** sağlayıcısını etkinleştir.
3. **Firestore Database** → Veritabanı oluştur → bölge seç (öneri: `eur3` veya `europe-west1`) → üretim modu.
4. **Cloud Messaging** otomatik gelir. iOS için APNs anahtarı: `03_BILDIRIMLER.md`.
5. Terminalde:
   ```bash
   firebase login
   cd siirhane
   flutterfire configure        # projeyi seç, android + ios işaretle
   ```
6. Kuralları, indexleri ve fonksiyonları yayınla:
   ```bash
   cd firebase
   firebase use --add           # projeni seç
   cd functions && npm install && cd ..
   firebase deploy --only firestore:rules,firestore:indexes
   firebase deploy --only functions
   ```
   Index oluşumu birkaç dakika sürer. Uygulamada bir liste "index gerekli" hatası verirse
   hata mesajındaki bağlantıya tıklayarak eksik indexi tek tıkla oluşturabilirsin.

7. **Fonksiyon bölgesi**: `firebase/functions/src/index.ts` içindeki `region` ile
   `lib/core/config/app_config.dart` içindeki `functionsRegion` **aynı** olmalı (varsayılan `europe-west1`).

## İlk admini atama
Admin yetkisi uygulamadan verilemez (güvenlik). Bir kez bilgisayardan verirsin:

1. Önce uygulamada normal bir hesap oluştur.
2. Firebase Console → Proje ayarları → Hizmet hesapları → **Yeni özel anahtar oluştur** (JSON iner).
   Bu dosya çok gizlidir; repoya koyma, kimseyle paylaşma.
3. ```bash
   cd firebase/functions
   export GOOGLE_APPLICATION_CREDENTIALS=/yol/anahtar.json
   node scripts/set-admin.js senin@mailin.com
   ```
4. Uygulamadan çıkış yap, tekrar giriş yap → Ayarlar'da **Yönetim paneli** görünür.

## Veri modeli (özet)

| Koleksiyon | İçerik |
|---|---|
| `users/{uid}` | herkese açık: takma ad, bio, sayaçlar, dil, engel durumu |
| `users/{uid}/private/info` | ad, soyad, e-posta — **yalnızca sahibi ve admin okur** |
| `users/{uid}/blocks/{hedef}` | engellediğim kullanıcılar (engellenen kişi kendi kaydını okuyabilir) |
| `users/{uid}/tokens/{token}` | bildirim cihaz anahtarları |
| `users/{uid}/notifications/*` | bildirim kutusu (yalnızca sunucu yazar) |
| `nicknames/{küçükharf}` | takma ad benzersizliği |
| `poems/{id}` (+ `comments`, `reactions`) | şiirler; sayaçları sunucu günceller |
| `conversations/{a_b}` (+ `messages`) | sohbetler |
| `reports/{id}` | şikayetler |

## Güvenlik tasarımı
- Sayaçları (beğeni, yorum, şiir sayısı) istemci yazamaz; Cloud Functions günceller → sahte beğeni sayısı yok.
- Engelli kullanıcı yeni şiir / yorum / mesaj / şikayet yazamaz (kurallar + Auth hesabı devre dışı).
- Engellenen kullanıcı, engelleyene mesaj yazamaz (Firestore kuralı, istemciye güvenilmez).
- Uygunsuz içerik istemcide uyarılır, sunucuda ayrıca silinir (`moderation.ts`).
- Ad-soyad ve e-posta ayrı belgede; başkaları göremez.
- Admin kontrolü Auth token'ındaki `admin` claim'iyle yapılır, Firestore belgesiyle değil (taklit edilemez).
