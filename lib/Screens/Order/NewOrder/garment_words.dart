import 'package:flutter/widgets.dart';

/// Hindi names and a picture for the garments and measurements tailors use
/// every day. The database keeps English names (Shirt, Chest…); these are
/// only what the screen shows, so a tailor reads "कमीज़" and "छाती".
class GarmentWords {
  GarmentWords._();

  static const Map<String, String> _garmentHindi = {
    'shirt': 'कमीज़',
    'pant': 'पैंट',
    'trouser': 'पैंट',
    'jeans': 'जींस',
    'kurta': 'कुर्ता',
    'kurti': 'कुर्ती',
    'pyjama': 'पजामा',
    'pajama': 'पजामा',
    'blouse': 'ब्लाउज़',
    'suit': 'सूट',
    'kameez': 'कमीज़ (सूट)',
    'salwar': 'सलवार',
    'lehenga': 'लहंगा',
    'saree': 'साड़ी',
    'sari': 'साड़ी',
    'sherwani': 'शेरवानी',
    'jacket': 'जैकेट',
    'coat': 'कोट',
    'blazer': 'ब्लेज़र',
    'waistcoat': 'वेस्टकोट',
    'dress': 'ड्रेस',
    'skirt': 'स्कर्ट',
    'frock': 'फ्रॉक',
  };

  // Emoji draw on every Android phone with no image files to ship.
  static const Map<String, String> _garmentPicture = {
    'shirt': '👔',
    'pant': '👖',
    'trouser': '👖',
    'jeans': '👖',
    'pyjama': '👖',
    'pajama': '👖',
    'salwar': '👖',
    'kurta': '👘',
    'kurti': '👘',
    'kameez': '👘',
    'blouse': '👚',
    'suit': '👗',
    'dress': '👗',
    'frock': '👗',
    'lehenga': '👗',
    'skirt': '👗',
    'saree': '🥻',
    'sari': '🥻',
    'sherwani': '🧥',
    'jacket': '🧥',
    'coat': '🧥',
    'blazer': '🧥',
    'waistcoat': '🦺',
  };

  static const Map<String, String> _fieldHindi = {
    'length': 'लंबाई',
    'chest': 'छाती',
    'bust': 'छाती',
    'waist': 'कमर',
    'hip': 'हिप',
    'seat': 'सीट',
    'shoulder': 'कंधा',
    'sleeve': 'आस्तीन',
    'sleeve length': 'आस्तीन',
    'neck': 'गला',
    'collar': 'कॉलर',
    'front neck': 'आगे का गला',
    'back neck': 'पीछे का गला',
    'armhole': 'मुड्ढा',
    'thigh': 'जांघ',
    'knee': 'घुटना',
    'bottom': 'मोहरी',
    'calf': 'पिंडली',
    'cuff': 'कफ़',
    'wrist': 'कलाई',
    'bicep': 'बाजू',
    'inseam': 'अंदर की लंबाई',
    'crotch': 'मूढ़ी',
  };

  static String _key(String name) => name.trim().toLowerCase();

  /// The garment's word in the current language, e.g. "कमीज़" for Shirt in
  /// Hindi. Unknown garments keep the name the shop typed.
  static String garment(BuildContext context, String name) =>
      _isHindi(context) ? _match(_garmentHindi, name) ?? name : name;

  /// A measurement's word in the current language, e.g. "छाती" for Chest.
  static String field(BuildContext context, String name) =>
      _isHindi(context) ? _fieldHindi[_key(name)] ?? name : name;

  /// A picture for the garment; a pair of scissors when we don't know it.
  static String picture(String name) => _match(_garmentPicture, name) ?? '✂️';

  static bool _isHindi(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'hi';

  // Exact name first, then any known word inside it ("Men's Shirt" → shirt).
  static String? _match(Map<String, String> words, String name) {
    final key = _key(name);
    if (words.containsKey(key)) return words[key];
    for (final entry in words.entries) {
      if (key.contains(entry.key)) return entry.value;
    }
    return null;
  }
}
