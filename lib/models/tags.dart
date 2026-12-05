// lib/models/tags.dart

/// Normalised form of a tag name.
///
/// Two names are the same tag when their keys are equal: case and accents do
/// not matter, and runs of whitespace collapse. The display name stays as the
/// user typed it; only the key is compared and stored as unique.
String tagKey(String name) {
  final trimmed = name.trim().toLowerCase();
  final buffer = StringBuffer();
  for (final char in trimmed.split('')) {
    buffer.write(_foldings[char] ?? char);
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Latin letters folded to their plain form. Covers the languages the app
/// ships in (pt, en, fr, de, it, es) and the common names typed in them.
const Map<String, String> _foldings = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a',
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i',
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o',
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u',
  'ç': 'c', 'ñ': 'n', 'ý': 'y', 'ÿ': 'y',
  'ß': 'ss', 'æ': 'ae', 'œ': 'oe', 'ø': 'o', 'ł': 'l', 'đ': 'd',
};
