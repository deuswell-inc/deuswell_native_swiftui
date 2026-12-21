import 'dart:ui' show Color;

/// Serialization helpers for converting Flutter [Color] values to and from
/// unambiguous 32-bit ARGB integers (`0xAARRGGBB`).
abstract final class DeusNativeColorCodec {
  /// Encodes a [Color] to a 32-bit unsigned ARGB integer.
  static int? encode(Color? color) {
    if (color == null) return null;
    final a = (color.a * 255.0).round().clamp(0, 255);
    final r = (color.r * 255.0).round().clamp(0, 255);
    final g = (color.g * 255.0).round().clamp(0, 255);
    final b = (color.b * 255.0).round().clamp(0, 255);
    return (a << 24) | (r << 16) | (g << 8) | b;
  }

  /// Decodes a 32-bit ARGB integer into a [Color].
  static Color? decode(Object? value) {
    if (value is! int) return null;
    return Color(value & 0xFFFFFFFF);
  }
}
