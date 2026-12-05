/// Memotong [text] menjadi paling banyak [maxWords] kata, seperti filter
/// `truncatewords` Django yang dipakai kartu Batik Story di web.
String truncateWords(String text, int maxWords) {
  final words = text
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .toList();
  if (words.length <= maxWords) return words.join(' ');
  return '${words.take(maxWords).join(' ')} …';
}
