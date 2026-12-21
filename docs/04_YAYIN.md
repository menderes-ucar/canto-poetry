# 4) Yayın kontrol listesi

## Hesaplar
- [ ] Google Play Console hesabı (tek seferlik ücret)
- [ ] Apple Developer Program (yıllık ücret)
- [ ] Gizlilik Politikası ve Kullanım Koşulları sayfaları (herkese açık URL) → `app_config.dart`'a yaz
- [ ] Destek e-postası → `app_config.dart`

## Kullanıcı içeriği (UGC) zorunlulukları — ÇOK ÖNEMLİ
Şiir, yorum ve mesaj "kullanıcı üretimi içerik"tir. Apple (Kural 1.2) ve Google Play bunun için şunları ister:

| Gereklilik | Durum |
|---|---|
| Uygunsuz içeriği bildirme (şikayet) | ✅ şiir ve yorumda var |
| Kullanım koşullarında kabul edilemez içerik kuralı | ✅ kayıtta kabul kutusu + yazma ekranı uyarısı (koşul metnini sen yazmalısın) |
| Yöneticinin içerik silmesi / kullanıcı engellemesi | ✅ admin paneli |
| Uygulama içinden hesap silme | ✅ Ayarlar → Hesabı sil |
| Destek iletişim bilgisi | ✅ Ayarlar → Destek |
| Kullanıcının başka kullanıcıyı engellemesi (sohbette) | ✅ sohbet ekranı → ⋮ menüsü; engellenen mesaj yazamaz (kurallarla sunucuda zorlanır) |
| Uygunsuz içerik filtresi | ⚠️ var (istemci + sunucu), ama kelime listesi **kısa bir başlangıç (tr + en)** — tüm diller için genişlet |
| Şikayetlere hızlı yanıt süreci (ör. 24 saat) | ⚠️ süreç sana ait: admin panelini düzenli kontrol et |

Filtre listesini yayından önce genişletmeden App Store / Play incelemesinde "yetersiz moderasyon" geri bildirimi alabilirsin.

## Android
1. İmza anahtarı oluştur, `android/key.properties` ve `build.gradle` imzalama ayarlarını yap
   (https://docs.flutter.dev/deployment/android). Anahtarı **yedekle**; kaybedersen güncelleme atamazsın.
2. Uygulama simgesi ve açılış ekranı: `flutter_launcher_icons` paketi önerilir.
3. `flutter build appbundle --release`
4. Play Console → yeni uygulama → **Veri güvenliği** formu: toplanan veriler = ad, e-posta, kullanıcı
   içeriği (şiir/yorum/mesaj), cihaz kimliği (bildirim token'ı). Hesap silme URL'si/yolu: uygulama içi.
5. İçerik derecelendirme anketi (UGC işaretle), hedef kitle (13+/18+ kararı sana ait).
6. Önce **Dahili test** → **Kapalı test** (yeni bireysel hesaplarda belirli sayıda test kullanıcısı
   ve süre şartı olabilir; güncel kuralı Play Console'da kontrol et) → Üretim.

## iOS
1. Xcode → Signing → takımını seç; Bundle ID'yi App Store Connect'te oluştur.
2. `flutter build ipa --release` → Transporter veya Xcode ile yükle.
3. App Store Connect: ekran görüntüleri, açıklama, gizlilik "beslenme etiketleri", yaş sınırı.
4. Gizlilik politikası URL'si ve (UGC için) destek URL'si zorunlu.
5. İnceleme notuna **test hesabı** (e-posta/şifre) ve admin özelliklerini yaz.
6. TestFlight ile gerçek cihazlarda önce test et.

## Yayın öncesi son test listesi
- [ ] Kayıt → giriş → çıkış → şifre sıfırlama
- [ ] Aynı takma adla ikinci kayıt reddediliyor
- [ ] Şiir yaz → akışta görünüyor; dil ve konu filtreleri tek tek ve birlikte çalışıyor
- [ ] İlk 25 sekmesi beğeniye göre sıralı
- [ ] Beğen / beğenme / geri al; sayaçlar birkaç saniye içinde sunucudan güncelleniyor
- [ ] Yorum ekle / sil; şikayet et
- [ ] Görsel ve PDF paylaşımı (Arapça, Tayca, Çince, Korece şiirle de dene)
- [ ] İki hesapla mesajlaşma, rozet, bildirim (uygulama açık / arka planda / kapalı)
- [ ] 3 tema × 13 dil gezinti; Arapça'da sağdan sola düzen
- [ ] Admin: şikayet gör → sil / reddet; kullanıcı engelle → o kullanıcı giriş yapamıyor
- [ ] Hesap silme: şiirler, yorumlar, sohbetler, takma ad serbest kalıyor
- [ ] Uçak modunda hata ekranları ve "tekrar dene"
