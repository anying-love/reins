/// The language a chat message is written in.
///
/// The generated chat title has to be written in the language the user wrote
/// in, so the first message of a chat is inspected before the title request
/// is sent.
enum MessageLanguage {
  chinese('zh', '简体中文'),
  english('en', 'English'),
  french('fr', 'Français'),
  portuguese('pt', 'Português'),
  indonesian('id', 'Bahasa Indonesia'),
  turkish('tr', 'Türkçe'),

  /// The language could not be determined.
  ///
  /// The title prompt then asks the model to answer in the language of the
  /// message itself, which covers the languages the app does not ship a
  /// translation for.
  unknown('', '');

  const MessageLanguage(this.code, this.displayName);

  /// The language code, as it is used in the app settings.
  final String code;

  /// The name of the language, written in that language.
  final String displayName;

  /// Detects the language [text] is written in.
  ///
  /// The detection is a heuristic: the scripts decide first, and the words
  /// of the message decide between the languages that share a script. A
  /// message that carries no usable signal returns [MessageLanguage.unknown]
  /// instead of guessing.
  static MessageLanguage detect(String text) {
    if (text.trim().isEmpty) return MessageLanguage.unknown;

    // Scripts that are not written in a Latin alphabet are left to the
    // model: it follows the language of the message on its own.
    if (_containsAny(text, _kana) ||
        _containsAny(text, _hangul) ||
        _containsAny(text, _cyrillic)) {
      return MessageLanguage.unknown;
    }

    // Chinese is the only supported language that does not use a Latin
    // alphabet, so the ideographs decide on their own.
    final ideographs = _countInRanges(text, _ideographs);
    if (ideographs > 0) {
      final letters = ideographs + _countInRanges(text, _latinLetters);
      if (ideographs * 5 >= letters) {
        return MessageLanguage.chinese;
      }
    }

    final words = _words(text);

    var best = MessageLanguage.unknown;
    var bestScore = 0;

    for (final language in MessageLanguage.values) {
      final vocabulary = _vocabulary[language];
      if (vocabulary == null) continue;

      var score = words.where(vocabulary.contains).length;
      score += _countDistinct(text, _distinctCharacters[language]) * 3;

      if (score > bestScore) {
        bestScore = score;
        best = language;
      }
    }

    return best;
  }
}

/// The words that give a language away.
///
/// The lists only hold words that are unlikely in another supported
/// language, so a message in one language does not score for another.
const Map<MessageLanguage, Set<String>> _vocabulary = {
  MessageLanguage.english: {
    'the', 'is', 'are', 'was', 'were', 'be', 'been', 'this', 'that', 'these',
    'what', 'which', 'who', 'how', 'why', 'when', 'where', 'can', 'could',
    'would', 'should', 'will', 'shall', 'may', 'might', 'must', 'does', 'did',
    'have', 'has', 'had', 'please', 'help', 'write', 'make', 'create', 'show',
    'explain', 'tell', 'need', 'want', 'give', 'hello', 'hey', 'thanks',
    'about', 'into', 'some', 'any', 'all', 'use', 'using', 'build', 'code',
    'function', 'here', 'there', 'and', 'you', 'your', 'our', 'with', 'from',
  },
  MessageLanguage.french: {
    'bonjour', 'salut', 'merci', 'comment', 'pourquoi', 'quoi', 'quel',
    'quelle', 'être', 'avec', 'pour', 'dans', 'très', 'où', 'vous', 'votre',
    'cette', 'ces', 'une', 'des', 'les', 'mais', 'donc', 'parce', 'besoin',
    'aide', 'peux', 'faire', 'écrire', 'écris', 'montre', 'explique',
    'qu\'est', 'c\'est', 'y', 'aussi', 'nous', 'elles', 'leur', 'sans',
    'sous', 'entre', 'chaque', 'même', 'tout', 'tous', 'faut', 'veux',
  },
  MessageLanguage.portuguese: {
    'olá', 'obrigado', 'obrigada', 'você', 'não', 'está', 'então', 'muito',
    'qual', 'como', 'sim', 'português', 'é', 'são', 'para', 'com', 'uma',
    'isso', 'isto', 'aquilo', 'porque', 'quando', 'onde', 'pode', 'fazer',
    'ajuda', 'precisa', 'sabe', 'também', 'já', 'mas', 'se', 'nós', 'funciona',
    'crie', 'criar', 'escreva', 'mostre', 'explique', 'meu', 'minha',
    'fala', 'preciso', 'quero', 'vamos', 'código', 'posso', 'programa',
  },
  MessageLanguage.indonesian: {
    'apa', 'bagaimana', 'mengapa', 'terima', 'kasih', 'tolong', 'saya',
    'kamu', 'anda', 'tidak', 'bisa', 'boleh', 'silakan', 'sekarang', 'buat',
    'bantu', 'jelaskan', 'tulis', 'menulis', 'membuat', 'menampilkan',
    'menunjukkan', 'yang', 'dan', 'ke', 'cara', 'kode', 'program',
    'dari', 'untuk', 'dengan', 'ini', 'itu', 'adalah', 'atau',
    'kami', 'kita', 'mereka', 'perlu', 'dong', 'sudah', 'belum',
    'halo', 'mohon',
  },
  MessageLanguage.turkish: {
    'nasıl', 'nedir', 'neden', 'için', 'ile', 'çok', 'var', 'yok',
    'merhaba', 'teşekkür', 'güzel', 'lütfen', 'yardım', 'yapabilir', 'yaz',
    'oluştur', 'göster', 'açıkla', 'anlat', 'ben', 'sen', 'biz', 'siz', 'evet',
    'hayır', 'istersen', 'hakkında', 'olan', 'değil', 'bir', 've', 'bu',
    'şey', 'gibi', 'daha', 'sonra', 'şeyler', 'günaydın',
  },
};

/// The characters that only one of the supported languages uses.
///
/// They are a stronger signal than the words, so they are worth more.
const Map<MessageLanguage, Set<int>> _distinctCharacters = {
  MessageLanguage.turkish: {0x0131, 0x0130, 0x011F, 0x015F}, // ı İ ğ ş
  MessageLanguage.portuguese: {0x00E3, 0x00F5}, // ã õ
  MessageLanguage.french: {0x0153, 0x00EB, 0x00EF, 0x00FB}, // œ ë ï û
};

/// The Japanese kana.
const List<List<int>> _kana = [
  [0x3040, 0x309F],
  [0x30A0, 0x30FF],
];

/// The Korean hangul.
const List<List<int>> _hangul = [
  [0xAC00, 0xD7AF],
  [0x1100, 0x11FF],
];

/// The Cyrillic alphabet.
const List<List<int>> _cyrillic = [
  [0x0400, 0x04FF],
];

/// The CJK ideographs.
const List<List<int>> _ideographs = [
  [0x3400, 0x4DBF],
  [0x4E00, 0x9FFF],
  [0xF900, 0xFAFF],
];

/// The Latin letters, including the accented ones the supported languages
/// use.
const List<List<int>> _latinLetters = [
  [0x41, 0x5A],
  [0x61, 0x7A],
  [0x00C0, 0x024F],
  [0x1E00, 0x1EFF],
];

/// Splits [text] into the words it contains.
///
/// Only letter runs are words, so punctuation and digits separate them.
List<String> _words(String text) {
  final words = <String>[];
  final buffer = StringBuffer();

  for (final rune in text.runes) {
    if (_isLatinLetter(rune)) {
      buffer.writeCharCode(rune);
    } else if (buffer.isNotEmpty) {
      words.add(buffer.toString().toLowerCase());
      buffer.clear();
    }
  }

  if (buffer.isNotEmpty) {
    words.add(buffer.toString().toLowerCase());
  }

  return words;
}

bool _isLatinLetter(int rune) {
  for (final range in _latinLetters) {
    if (rune >= range[0] && rune <= range[1]) return true;
  }
  return false;
}

/// Counts the characters of [text] that fall into one of [ranges].
int _countInRanges(String text, List<List<int>> ranges) {
  var count = 0;

  for (final rune in text.runes) {
    for (final range in ranges) {
      if (rune >= range[0] && rune <= range[1]) {
        count++;
        break;
      }
    }
  }

  return count;
}

/// Whether [text] holds a character of one of [ranges].
bool _containsAny(String text, List<List<int>> ranges) {
  for (final rune in text.runes) {
    for (final range in ranges) {
      if (rune >= range[0] && rune <= range[1]) return true;
    }
  }
  return false;
}

/// Counts how many of the [codePoints] occur in [text].
int _countDistinct(String text, Set<int>? codePoints) {
  if (codePoints == null || codePoints.isEmpty) return 0;

  var count = 0;
  for (final codePoint in codePoints) {
    if (text.runes.contains(codePoint)) count++;
  }

  return count;
}
