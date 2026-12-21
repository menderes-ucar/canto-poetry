/// Uygulama genelindeki sabitler. Uygulama adını / iletişim bilgilerini
/// değiştirmek için sadece bu dosyayı düzenlemeniz yeterlidir.
class AppConfig {
  AppConfig._();

  // TODO(release): Gerçek ad, e-posta ve bağlantılarla değiştirin.
  static const appName = 'Canto';
  static const supportEmail = 'destek@example.com';
  static const privacyUrl = 'https://example.com/privacy';
  static const termsUrl = 'https://example.com/terms';

  /// Cloud Functions bölgesi. functions/src/index.ts içindeki REGION ile aynı olmalı.
  static const functionsRegion = 'europe-west1';

  static const androidChannelId = 'siirhane_default';
  static const androidChannelName = 'Canto';

  static const pageSize = 15;
  static const topLimit = 25;
  static const poemTitleMax = 80;
  static const poemContentMax = 3000;
  static const int poemImagesMax = 6;
  static const commentMax = 500;
  static const messageMax = 1000;
  static const bioMax = 160;
}
