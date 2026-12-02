/// Tailors measure in inches and quarters: 38½, 15¼, 40¾.
///
/// Values are stored as plain decimals ("38.5") so the server and reports
/// can do maths on them, and shown with the fraction a tailor writes.
class InchFormat {
  InchFormat._();

  static const Map<String, String> fractionKeys = {
    '¼': '.25',
    '½': '.5',
    '¾': '.75',
  };

  /// "38.5" → "38½", "15.25" → "15¼", "40" → "40", "12.3" → "12.3".
  static String show(String stored) {
    final value = double.tryParse(stored);
    if (value == null) return stored;
    final whole = value.truncate();
    final rest = ((value - whole) * 100).round();
    final fraction = switch (rest) {
      25 => '¼',
      50 => '½',
      75 => '¾',
      0 => '',
      _ => null,
    };
    if (fraction == null) return stored;
    return whole == 0 && fraction.isNotEmpty ? fraction : '$whole$fraction';
  }
}

/// What the tailor types on the keypad, kept as they see it ("38½"), and
/// turned into the stored decimal ("38.5") whenever it changes.
class TypedNumber {
  TypedNumber._();

  static const int _maxLength = 7;

  /// The new typed text after pressing [key] ("0"–"9", ".", "¼", "½", "¾",
  /// "00" or "⌫"). Keys that would make a nonsense number are ignored.
  static String press(String typed, String key) {
    if (key == '⌫') {
      return typed.isEmpty ? typed : typed.substring(0, typed.length - 1);
    }
    final endsWithFraction =
        typed.isNotEmpty && InchFormat.fractionKeys.containsKey(typed[typed.length - 1]);

    if (InchFormat.fractionKeys.containsKey(key)) {
      if (typed.contains('.')) return typed; // 38.5 and ½ don't mix
      final whole = endsWithFraction ? typed.substring(0, typed.length - 1) : typed;
      return '$whole$key';
    }
    if (endsWithFraction || typed.length >= _maxLength) return typed;
    if (key == '.') {
      if (typed.contains('.')) return typed;
      return typed.isEmpty ? '0.' : '$typed.';
    }
    if (typed.isEmpty && key == '00') return typed;
    if (typed == '0' && key != '.') return key == '00' ? typed : key;
    return '$typed$key';
  }

  /// "38½" → "38.5", "15.25" → "15.25", "½" → "0.5", "" → "".
  static String toStored(String typed) {
    if (typed.isEmpty) return '';
    final last = typed[typed.length - 1];
    final fraction = InchFormat.fractionKeys[last];
    if (fraction != null) {
      final whole = typed.substring(0, typed.length - 1);
      final value = (double.tryParse(whole.isEmpty ? '0' : whole) ?? 0) +
          double.parse('0$fraction');
      return _plain(value);
    }
    final value = double.tryParse(typed.endsWith('.') ? '${typed}0' : typed);
    return value == null ? '' : _plain(value);
  }

  static String _plain(double value) {
    if (value == value.roundToDouble()) return value.toStringAsFixed(0);
    return value.toString();
  }
}
