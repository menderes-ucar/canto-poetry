class AppLanguage {
  const AppLanguage(this.code, this.nativeName, this.flag);

  final String code;
  final String nativeName;
  final String flag;
}

/// Desteklenen diller. Yeni dil eklemek için:
/// 1) strings/strings_xx.dart dosyası oluştur, 2) all_strings.dart'a ekle,
/// 3) aşağıdaki listeye ekle. (test/l10n_test.dart eksik anahtarları yakalar.)
const List<AppLanguage> supportedLanguages = [
  AppLanguage('tr', 'Türkçe', '🇹🇷'),
  AppLanguage('en', 'English', '🇬🇧'),
  AppLanguage('fr', 'Français', '🇫🇷'),
  AppLanguage('it', 'Italiano', '🇮🇹'),
  AppLanguage('de', 'Deutsch', '🇩🇪'),
  AppLanguage('ru', 'Русский', '🇷🇺'),
  AppLanguage('ar', 'العربية', '🇸🇦'),
  AppLanguage('el', 'Ελληνικά', '🇬🇷'),
  AppLanguage('pt', 'Português', '🇵🇹'),
  AppLanguage('es', 'Español', '🇪🇸'),
  AppLanguage('th', 'ไทย', '🇹🇭'),
  AppLanguage('zh', '中文', '🇨🇳'),
  AppLanguage('ko', '한국어', '🇰🇷'),
];

bool isSupportedLanguage(String code) =>
    supportedLanguages.any((l) => l.code == code);

AppLanguage languageByCode(String code) => supportedLanguages.firstWhere(
      (l) => l.code == code,
      orElse: () => supportedLanguages[1],
    );
