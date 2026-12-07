
String stripHtml(String input) {
  return input
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .trim();
}

String ringkas(String input, {int maksimal = 90}) {
  final rapat = input.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (rapat.length <= maksimal) return rapat;
  return '${rapat.substring(0, maksimal).trimRight()}...';
}