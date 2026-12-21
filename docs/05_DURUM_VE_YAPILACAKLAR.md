# 5) Dürüst durum raporu

## Ne doğrulandı, ne doğrulanmadı

| Parça | Durum |
|---|---|
| Cloud Functions (TypeScript) | ✅ Gerçekten **derlendi** (`tsc` hatasız, Node 24, firebase-admin 13, firebase-functions 7) — ama **canlı Firebase'de çalıştırılmadı** |
| 13 dilin çeviri anahtarları | ✅ Betikle doğrulandı: her dilde aynı 118 anahtar, hiçbiri boş değil |
| İçerik filtresi (sunucu) | ✅ Derlenen kodla 14 örnek vakada çalıştırıldı (büyük harf, noktalama, gizleme, tam-kelime) |
| Kodda kullanılan her çeviri anahtarı tabloda var | ✅ doğrulandı |
| Tüm Dart `import` yolları, bağımlılıklar, DI kayıtları | ✅ betikle doğrulandı (eksik yok) |
| Firestore kuralları / index JSON'ları | ⚠️ yazım ve JSON geçerliliği kontrol edildi; **emülatörde test edilmedi** |
| **Flutter / Dart kodu** | ❌ **Derlenmedi, çalıştırılmadı, `flutter analyze` / `flutter test` koşulmadı.** Bu ortamda Flutter SDK indirilemedi (ağ erişimi kapalı) |

Yani: uygulama kodu eksiksiz yazıldı ve elle dikkatle gözden geçirildi, fakat bir Flutter derleyicisinden
geçmedi. İlk `flutter analyze` çıktısında küçük hatalar (örn. paket sürümü farkından kaynaklanan
API adları, kullanılmayan import uyarıları) çıkması **normaldir**. Çıktıyı yapıştırırsan düzeltiriz.
Bu olmadan "yayına hazır, test edilmiş" diyemem.

Bilinen olası sürtünme noktaları:
- `lib/core/theme/app_theme.dart`: Flutter sürümüne göre `InputDecorationTheme` / `TabBarTheme` türleri
  `...ThemeData` olarak istenebilir.
- Paket sürümleri `pubspec.yaml` içinde elle yazıldı (pub.dev'e erişilemedi); `flutter pub upgrade --major-versions`
  ve ardından analiz önerilir.
- Android'de `flutter_local_notifications` için ek Gradle ayarı gerekebilir (bkz. paket README).

## Yayından ÖNCE eklenmesi gerekenler
1. **Filtre kelime listesini genişlet** — `lib/core/utils/content_filter.dart` ve `firebase/functions/src/moderation.ts` (iki liste aynı olmalı). Şu an yalnızca kısa tr + en başlangıç listesi var; 11 dil için kapsama yok.
2. **Gizlilik Politikası ve Kullanım Koşulları** metinlerini yaz ve yayınla (URL'leri `app_config.dart`'a gir).
3. **Uygulama simgesi ve açılış ekranı** — şu an Flutter varsayılan simgesi.
4. **Gerçek cihazda uçtan uca test** (özellikle iOS bildirimleri).

## Bilinen sınırlar (bilinçli basitlik)
- Engelleme yalnızca **mesajlaşmayı** ve kullanıcı aramasını etkiler; engellediğin kişinin şiirleri akışta görünmeye devam eder.
- Filtre yalnızca tam kelime eşleştirir; yaratıcı yazımlar / başka dillerdeki küfürler geçebilir (şikayet + admin paneli yedek ağıdır).
- Şiir düzenleme yok (yalnızca silme). Eklemesi kolay: kurallarda `update` kapalı, açılıp alanlar sınırlanmalı.
- Takma ad değiştirilemez (benzersizlik rezervasyonu nedeniyle).
- E-posta doğrulama zorunlu değil. İstersen `sendEmailVerification` ve giriş kapısı eklenebilir.
- Şiir arama (metin içinde) yok; kullanıcı araması takma adın **başına** göre çalışır.
- Günün şiiri bildirimi uygulama içi kutuda görünmez (konu bildirimi; kişi bazlı kayıt yazılmaz).
- Profil fotoğrafı yok (renkli baş harf avatarı); Storage gerektirmediği için bilerek eklenmedi.
- Mesajlarda "yazıyor…" ve görsel/dosya gönderimi yok.
- Çok büyük ölçekte (on binlerce kullanıcı) kullanıcı araması ve geri çağırma taraması için Algolia/Typesense ve
  sayfalı tarama düşünülmeli.

## Sonraki önerilen sürümler
Şiir düzenleme · kaydedilenler/favoriler · takip sistemi · haftanın şairi · Crashlytics ve Analytics ·
e-posta doğrulama · Google/Apple ile giriş (iOS'ta Apple ile giriş, başka sosyal giriş sunarsan zorunlu olur).
