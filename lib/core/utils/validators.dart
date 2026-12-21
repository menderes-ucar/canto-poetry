class Validators {
  Validators._();

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _nick = RegExp(r'^[A-Za-z0-9_]{3,20}$');
  static final _link = RegExp(r'(https?://|www\.)', caseSensitive: false);

  static bool isEmail(String v) => _email.hasMatch(v.trim());
  static bool isNickname(String v) => _nick.hasMatch(v.trim());
  static bool isPassword(String v) => v.length >= 8;
  static bool hasLink(String v) => _link.hasMatch(v);
}
