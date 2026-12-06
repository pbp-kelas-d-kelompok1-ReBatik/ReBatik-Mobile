/// Potong teks maksimal [maxWords] kata.
String truncateWords(String text, int maxWords) {
  final words = text
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .toList();
  if (words.length <= maxWords) return words.join(' ');
  return '${words.take(maxWords).join(' ')} …';
}

/// Kalimat pertama buat kutipan.
String firstSentence(String text, {int maxChars = 110}) {
  final clean = text.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (clean.isEmpty) return '';
  final match = RegExp(r'[.!?](\s|$)').firstMatch(clean);
  final sentence = match == null ? clean : clean.substring(0, match.start + 1);
  if (sentence.length <= maxChars) return sentence;
  final cut = sentence.substring(0, maxChars);
  final space = cut.lastIndexOf(' ');
  return '${(space > 0 ? cut.substring(0, space) : cut).trimRight()}…';
}
