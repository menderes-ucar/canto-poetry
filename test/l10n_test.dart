import 'package:flutter_test/flutter_test.dart';
import 'package:siirhane/core/constants/poem_topics.dart';
import 'package:siirhane/core/l10n/app_language.dart';
import 'package:siirhane/core/l10n/strings/all_strings.dart';
import 'package:siirhane/core/utils/content_filter.dart';
import 'package:siirhane/core/utils/validators.dart';
import 'package:siirhane/features/chat/domain/entities/chat_entities.dart';

void main() {
  group('Yerelleştirme', () {
    test('her desteklenen dilin çeviri tablosu var', () {
      for (final l in supportedLanguages) {
        expect(allStrings.containsKey(l.code), isTrue, reason: 'eksik dil: ${l.code}');
      }
    });

    test('tüm dillerde İngilizce ile aynı anahtarlar var', () {
      final base = allStrings['en']!.keys.toSet();
      for (final entry in allStrings.entries) {
        final keys = entry.value.keys.toSet();
        expect(base.difference(keys), isEmpty, reason: '${entry.key} eksik anahtar');
        expect(keys.difference(base), isEmpty, reason: '${entry.key} fazla anahtar');
      }
    });

    test('hiçbir çeviri boş değil', () {
      allStrings.forEach((lang, map) {
        map.forEach((k, v) => expect(v.trim(), isNotEmpty, reason: '$lang/$k boş'));
      });
    });

    test('her şiir konusunun çevirisi var', () {
      for (final t in poemTopics) {
        for (final map in allStrings.values) {
          expect(map.containsKey('topic_$t'), isTrue);
        }
      }
    });
  });

  group('Doğrulama', () {
    test('e-posta', () {
      expect(Validators.isEmail('a@b.co'), isTrue);
      expect(Validators.isEmail('a@b'), isFalse);
    });

    test('kullanıcı adı', () {
      expect(Validators.isNickname('sair_42'), isTrue);
      expect(Validators.isNickname('ab'), isFalse);
      expect(Validators.isNickname('boşluk var'), isFalse);
    });

    test('bağlantı tespiti', () {
      expect(Validators.hasLink('bak https://x.com'), isTrue);
      expect(Validators.hasLink('www.site.com'), isTrue);
      expect(Validators.hasLink('gül kokulu bir akşam'), isFalse);
    });
  });

  group('İçerik filtresi', () {
    test('temiz şiir geçer', () {
      expect(ContentFilter.isInappropriate('Gül kokulu bir akşam, yıldızlar sessiz'), isFalse);
      expect(ContentFilter.isInappropriate('götürdü beni rüzgar'), isFalse); // tam kelime
      expect(ContentFilter.isInappropriate('Aşk 1990 yazı'), isFalse);
    });

    test('küfür yakalanır (büyük harf, noktalama, gizleme)', () {
      expect(ContentFilter.isInappropriate('AMK bu ne'), isTrue);
      expect(ContentFilter.isInappropriate('shit.'), isTrue);
      expect(ContentFilter.isInappropriate('a\$\$hole'), isTrue);
      expect(ContentFilter.isInappropriate('orospu çocuğu'), isTrue);
    });
  });

  test('sohbet kimliği iki yönde de aynı', () {
    expect(conversationIdFor('b', 'a'), conversationIdFor('a', 'b'));
  });
}
