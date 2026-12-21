import 'package:flutter/painting.dart';

extension ColorX on Color {
  /// `withOpacity` yerine sürümler arası güvenli kısayol (0..1).
  Color o(double opacity) => withAlpha((opacity.clamp(0.0, 1.0) * 255).round());
}
