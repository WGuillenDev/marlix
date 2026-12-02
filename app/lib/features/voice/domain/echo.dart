List<String> speechWords(String text) {
  const accents = {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u', 'ñ': 'n'};
  final plain = text.toLowerCase().split('').map((c) => accents[c] ?? c).join();
  return plain.split(RegExp(r'[^a-z0-9]+')).where((word) => word.isNotEmpty).toList();
}

// The recognizer garbles marlix's own voice (`nos trae` heard as `nuestra`), so a
// longer phrase counts as echo when most of its words are in the reply.
const _echoShare = 0.7;
const _echoMinWords = 3;
// A bare stop word is the person even when the reply contains it: swallowing it
// would leave them unable to interrupt.
const _stopWords = {'para', 'pare', 'espera', 'basta', 'alto', 'stop', 'callate'};

bool isEchoOf(String heard, String said) {
  final words = speechWords(heard);
  if (words.isEmpty) return true;
  if (words.length <= 2 && words.every(_stopWords.contains)) return false;
  final spoken = speechWords(said).toSet();
  final inReply = words.where(spoken.contains).length;
  if (words.length < _echoMinWords) return inReply == words.length;
  return inReply / words.length >= _echoShare;
}
