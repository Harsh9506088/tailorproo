// ---------------------------------------------------------------------------
// Deterministic colour per garment category — same category always gets
// the same colour, whether it's a known keyword (Pant → light blue) or an
// unknown custom category (falls back to a hash-based palette colour).
// ---------------------------------------------------------------------------

import 'package:flutter/cupertino.dart';

class GarmentColors {
  static const Map<String, Color> _keywordMap = {
    'pant': Color(0xFF64B5F6),
    'trouser': Color(0xFF64B5F6),
    'jeans': Color(0xFF64B5F6),
    'shirt': Color(0xFF81C784),
    'kurta': Color(0xFFFFB74D),
    'kurti': Color(0xFFFFB74D),
    'blouse': Color(0xFFF06292),
    'saree': Color(0xFFBA68C8),
    'sari': Color(0xFFBA68C8),
    'suit': Color(0xFF4DB6AC),
    'sherwani': Color(0xFF4DB6AC),
    'jacket': Color(0xFF9575CD),
    'coat': Color(0xFF9575CD),
    'lehenga': Color(0xFFE57373),
    'dress': Color(0xFF7986CB),
    'skirt': Color(0xFF7986CB),
    'blazer': Color(0xFF4DD0E1),
  };

  static const List<Color> _fallbackPalette = [
    Color(0xFF64B5F6),
    Color(0xFF81C784),
    Color(0xFFFFB74D),
    Color(0xFFF06292),
    Color(0xFFBA68C8),
    Color(0xFF4DB6AC),
    Color(0xFF9575CD),
    Color(0xFFE57373),
    Color(0xFF7986CB),
    Color(0xFF4DD0E1),
  ];

  // Base colour for a garment name — used for chips (bold/saturated).
  static Color colorFor(String garmentName) {
    final name = garmentName.toLowerCase().trim();
    for (final entry in _keywordMap.entries) {
      if (name.contains(entry.key)) return entry.value;
    }
    if (name.isEmpty) return _fallbackPalette.first;
    final hash = name.codeUnits.fold<int>(0, (a, b) => a + b);
    return _fallbackPalette[hash % _fallbackPalette.length];
  }

  // Slightly darker shade — used for text/icons on light backgrounds so
  // it stays readable regardless of how light the base colour is.
  static Color darken(Color color, [double amount = 0.28]) {
    final hsl = HSLColor.fromColor(color);
    final darker = hsl.withLightness(
      (hsl.lightness - amount).clamp(0.0, 1.0),
    );
    return darker.toColor();
  }
}