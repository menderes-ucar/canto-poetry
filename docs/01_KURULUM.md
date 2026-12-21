# 1) Kurulum

## Gerekenler
- Flutter (en güncel stable) — https://docs.flutter.dev/get-started/install
- Android Studio (Android için) ve/veya Xcode (iOS için, yalnızca Mac)
- Node.js 24 ve `npm` (Cloud Functions için)
- Firebase CLI: `npm install -g firebase-tools`
- FlutterFire CLI: `dart pub global activate flutterfire_cli`

## Adımlar

### 1. Platform klasörlerini oluştur
Bu repo `lib/`, `test/`, `firebase/` ve `pubspec.yaml` içerir; `android/` ve `ios/` klasörleri **yoktur**
(Flutter SDK olmadan üretilemez). Proje klasöründe şunu çalıştır — mevcut dosyaların üzerine yazmaz:

```bash
cd siirhane
flutter create . --org com.senin.paketadi --project-name siirhane --platforms android,ios
```

`com.senin.paketadi` kalıcı uygulama kimliğindir (mağazada değiştirilemez). Kendi alan adınla belirle.

### 2. Paketleri indir ve analiz et
```bash
flutter pub get
flutter analyze
flutter test
```
`flutter analyze` çıktısını kontrol et. Kod, Flutter SDK olmadan yazıldı; küçük uyarılar / sürüm
kaynaklı küçük düzeltmeler çıkabilir (bkz. `05_DURUM_VE_YAPILACAKLAR.md`). Hata çıkarsa çıktıyı bana yapıştır, düzeltelim.

### 3. Firebase'i bağla
`docs/02_FIREBASE.md` adımlarını uygula. `flutterfire configure` komutu `lib/firebase_options.dart`
dosyasını gerçek ayarlarla **değiştirir** ve `google-services.json` / `GoogleService-Info.plist` dosyalarını yerleştirir.

### 4. Android ayarları
`android/app/build.gradle(.kts)` içinde:
- `minSdk` en az **23** olmalı (Firebase).
- Bildirim için `android/app/src/main/AndroidManifest.xml` içine `<manifest>` altına ekle:
  ```xml
  <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
  ```
- `flutter_local_notifications` için `compileOptions` içinde core library desugaring gerekebilir;
  paketin README'sindeki Android adımlarını izle.

### 5. iOS ayarları
- Xcode'da `ios/Runner.xcworkspace` aç → Signing & Capabilities → **Push Notifications** ve
  **Background Modes → Remote notifications** ekle.
- APNs anahtarını Firebase'e yükle (bkz. `03_BILDIRIMLER.md`).
- iOS minimum sürümü en az 13 olsun (`ios/Podfile`: `platform :ios, '13.0'`).

### 6. Çalıştır
```bash
flutter run
```

## Uygulama adını değiştirme
1. `lib/core/config/app_config.dart` → `appName`, `supportEmail`, `privacyUrl`, `termsUrl`
2. Android görünen ad: `android/app/src/main/AndroidManifest.xml` → `android:label`
3. iOS görünen ad: `ios/Runner/Info.plist` → `CFBundleDisplayName`
4. `pubspec.yaml` içindeki `name:` kod içi paket adıdır; **değiştirme** (tüm importlar buna bağlı).
   Değiştirmek istersen `siirhane` kelimesini tüm `lib/` ve `test/` içinde birlikte değiştir.
5. Mağaza adı mağaza panelinde ayrıca girilir.

## Yeni dil ekleme
1. `lib/core/l10n/strings/strings_xx.dart` oluştur (en dosyasını kopyala, çevir)
2. `all_strings.dart` içine ekle
3. `app_language.dart` içindeki listeye ekle
4. `firebase/functions/src/i18n.ts` içine bildirim metinlerini ekle
5. `flutter test` — eksik anahtarı otomatik yakalar
