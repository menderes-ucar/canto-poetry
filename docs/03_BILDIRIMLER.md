# 3) Bildirim sistemi

## Ne zaman, ne gider?

| Tür | Tetikleyici | Alıcı | Uygulama içi kutuda görünür |
|---|---|---|---|
| Mesaj | yeni mesaj | karşı taraf | hayır (sohbet listesinde rozet var) |
| Beğeni | şiir beğenildi | şiir sahibi | evet |
| Yorum | şiire yorum yapıldı | şiir sahibi | evet |
| Günün şiiri | her gün 18:00 (İstanbul) | o dili seçen herkes | hayır (konu bildirimi) |
| Geri çağırma | 3–30 gündür girmeyen kullanıcı, haftada en fazla 1 | kullanıcı | evet |

- Metinler alıcının **kendi dilinde** gönderilir (`firebase/functions/src/i18n.ts`, 13 dil).
- Kullanıcı Ayarlar'dan bildirimleri kapatırsa: sunucu göndermez, günün şiiri aboneliği de iptal olur.
- Kendi şiirini beğenmek / yorumlamak bildirim üretmez.
- Çıkış yapınca cihaz anahtarı silinir; aynı telefona giren başka biri eski hesabın bildirimini almaz.
- Bildirime dokununca ilgili şiir veya sohbet açılır (uygulama kapalıyken de).

## iOS için APNs (zorunlu)
1. Apple Developer hesabı (ücretli) → Certificates, Identifiers & Profiles → Keys → **APNs** anahtarı oluştur (.p8).
2. Firebase Console → Proje ayarları → Cloud Messaging → Apple uygulaması → **APNs Authentication Key** yükle
   (Key ID ve Team ID gerekir).
3. Xcode'da Push Notifications ve Background Modes (Remote notifications) yeteneklerini ekle.
4. **iOS simülatörde push test edilemez**; gerçek cihaz gerekir.

## Test
- Beğeni/yorum/mesaj: iki cihazda (veya cihaz + emülatör) iki hesapla dene.
- Günün şiiri / geri çağırma: Google Cloud Console → Cloud Scheduler → ilgili işi **Force run** yap.
- Firebase Console → Cloud Messaging → "Yeni kampanya" ile elle duyuru da gönderebilirsin
  (günlük konu: `daily_tr`, `daily_en` …).

## Bildirimleri ayarlama
- Saatler: `firebase/functions/src/index.ts` içinde `schedule: "0 18 * * *"` (cron biçimi).
- Geri çağırma sıklığı / gün sınırları: `reEngageUsers` içindeki `3 * DAY`, `30 * DAY`, `7 * DAY`.
- Metinler: `i18n.ts` (her dil için 3 farklı geri çağırma mesajı dönüşümlü gider).
- Çok sık bildirim kullanıcıyı uygulamayı silmeye iter; mevcut sınırlar bilerek ölçülüdür.
