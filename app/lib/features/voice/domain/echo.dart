List<String> speechWords(String text) {
  const accents = {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u', 'ñ': 'n'};
  final plain = text.toLowerCase().split('').map((c) => accents[c] ?? c).join();
  return plain.split(RegExp(r'[^a-z0-9]+')).where((word) => word.isNotEmpty).toList();
}

// The recognizer garbles marlix's own voice (`nos trae` heard as `nuestra`), so a
// longer phrase counts as echo when most of its words are in the reply.
const _echoShare = 0.7;
const _echoMinWords = 3;

bool isEchoOf(String heard, String said) {
  final words = speechWords(heard);
  if (words.isEmpty) return true;
  final spoken = speechWords(said).toSet();
  final inReply = words.where(spoken.contains).length;
  if (words.length < _echoMinWords) return inReply == words.length;
  return inReply / words.length >= _echoShare;
}
