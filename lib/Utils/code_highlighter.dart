import 'package:flutter/material.dart';

/// The kind of a token the highlighter produces.
enum CodeTokenKind {
  plain,
  keyword,
  type,
  builtin,
  string,
  number,
  comment,
  function,
  constant,
  tag,
  attribute,
  property,
  variable,
}

/// The colors the tokens of a code block are painted with.
///
/// The palette follows the one GitHub uses, because that is what most people
/// expect to see in a code block.
class CodeHighlightTheme {
  const CodeHighlightTheme({
    required this.comment,
    required this.keyword,
    required this.type,
    required this.builtin,
    required this.string,
    required this.number,
    required this.function,
    required this.constant,
    required this.tag,
    required this.attribute,
    required this.property,
    required this.variable,
  });

  /// The colors used on a light background.
  factory CodeHighlightTheme.light() => const CodeHighlightTheme(
    comment: Color(0xFF6A737D),
    keyword: Color(0xFFCF222E),
    type: Color(0xFF953800),
    builtin: Color(0xFF953800),
    string: Color(0xFF0A3069),
    number: Color(0xFF0550AE),
    function: Color(0xFF8250DF),
    constant: Color(0xFF0550AE),
    tag: Color(0xFF116329),
    attribute: Color(0xFF0550AE),
    property: Color(0xFF0550AE),
    variable: Color(0xFF953800),
  );

  /// The colors used on a dark background.
  factory CodeHighlightTheme.dark() => const CodeHighlightTheme(
    comment: Color(0xFF8B949E),
    keyword: Color(0xFFFF7B72),
    type: Color(0xFFFFA657),
    builtin: Color(0xFFFFA657),
    string: Color(0xFFA5D6FF),
    number: Color(0xFF79C0FF),
    function: Color(0xFFD2A8FF),
    constant: Color(0xFF79C0FF),
    tag: Color(0xFF7EE787),
    attribute: Color(0xFF79C0FF),
    property: Color(0xFF79C0FF),
    variable: Color(0xFFFFA657),
  );

  /// The theme that fits [brightness].
  factory CodeHighlightTheme.of(Brightness brightness) {
    return brightness == Brightness.dark
        ? CodeHighlightTheme.dark()
        : CodeHighlightTheme.light();
  }

  final Color comment;
  final Color keyword;
  final Color type;
  final Color builtin;
  final Color string;
  final Color number;
  final Color function;
  final Color constant;
  final Color tag;
  final Color attribute;
  final Color property;
  final Color variable;

  /// The color of a token of [kind].
  Color colorOf(CodeTokenKind kind) {
    switch (kind) {
      case CodeTokenKind.plain:
        return const Color(0xFFFFFFFF);
      case CodeTokenKind.keyword:
        return keyword;
      case CodeTokenKind.type:
        return type;
      case CodeTokenKind.builtin:
        return builtin;
      case CodeTokenKind.string:
        return string;
      case CodeTokenKind.number:
        return number;
      case CodeTokenKind.comment:
        return comment;
      case CodeTokenKind.function:
        return function;
      case CodeTokenKind.constant:
        return constant;
      case CodeTokenKind.tag:
        return tag;
      case CodeTokenKind.attribute:
        return attribute;
      case CodeTokenKind.property:
        return property;
      case CodeTokenKind.variable:
        return variable;
    }
  }
}

/// The lexical family a language belongs to.
///
/// The family decides how comments, strings and literals are recognized; the
/// language itself only carries the words that belong to it.
enum CodeFlavor {
  /// `//` comments, `/* */` blocks and quoted strings.
  cLike,

  /// `#` comments, quoted strings and triple quoted blocks.
  python,

  /// Quoted strings, where the string in front of a colon is a key.
  json,

  /// `#` comments, where the word in front of a colon is a key.
  yaml,

  /// `#` comments, quoted strings and `$` variables.
  shell,

  /// Tags, attributes and text.
  markup,

  /// Selectors, properties and values.
  style,

  /// `--` comments, quoted strings and case insensitive keywords.
  query,
}

/// The words and the lexical rules of a language.
class CodeLanguage {
  const CodeLanguage({
    required this.flavor,
    this.keywords = const {},
    this.types = const {},
    this.builtins = const {},
    this.caseSensitive = true,
    this.backtickStrings = false,
  });

  final CodeFlavor flavor;
  final Set<String> keywords;
  final Set<String> types;
  final Set<String> builtins;

  /// Whether the words are matched with their case.
  final bool caseSensitive;

  /// Whether a backtick opens a string, as it does in JavaScript.
  final bool backtickStrings;
}

/// A token of a highlighted source text.
class CodeToken {
  const CodeToken(this.kind, this.text);

  /// What the token stands for.
  final CodeTokenKind kind;

  /// The text of the token.
  final String text;

  @override
  String toString() => '${kind.name}: $text';
}

/// Collects the tokens of a source text.
///
/// The text that carries no meaning of its own is merged into one token, so
/// a source text does not turn into thousands of spans.
class _TokenBuilder {
  final List<CodeToken> _tokens = [];
  final StringBuffer _plain = StringBuffer();

  void addPlain(String text) => _plain.write(text);

  void add(CodeTokenKind kind, String text) {
    flush();
    _tokens.add(CodeToken(kind, text));
  }

  void flush() {
    if (_plain.isNotEmpty) {
      _tokens.add(CodeToken(CodeTokenKind.plain, _plain.toString()));
      _plain.clear();
    }
  }

  List<CodeToken> build() {
    flush();
    return _tokens;
  }
}

/// A syntax highlighter for the code blocks of an answer.
///
/// The highlighter is self-contained on purpose: it adds no dependency and
/// no asset to the app. It walks the source text once and recognizes the
/// comments, the strings, the numbers and the words of the language, which
/// is what a reader of a code block actually looks at.
class CodeHighlighter {
  /// Highlights [source] written in [language].
  ///
  /// A language the highlighter does not know is returned unchanged, so a
  /// code block is never lost.
  static TextSpan highlight(
    String source, {
    required String language,
    required CodeHighlightTheme theme,
    required TextStyle baseStyle,
  }) {
    final profile = _languages[language.trim().toLowerCase()];

    if (profile == null) {
      return TextSpan(style: baseStyle, text: source);
    }

    final tokens = _tokenize(source, profile);

    return TextSpan(
      style: baseStyle,
      children: [
        for (final token in tokens)
          TextSpan(
            style: baseStyle.copyWith(
              color: token.kind == CodeTokenKind.plain
                  ? baseStyle.color
                  : theme.colorOf(token.kind),
            ),
            text: token.text,
          ),
      ],
    );
  }

  /// Splits [source] written in [language] into its tokens.
  ///
  /// A language the highlighter does not know yields one plain token.
  static List<CodeToken> tokenize(String source, {required String language}) {
    final profile = _languages[language.trim().toLowerCase()];

    if (profile == null) {
      return [CodeToken(CodeTokenKind.plain, source)];
    }

    return _tokenize(source, profile);
  }

  /// The languages the highlighter knows.
  static Set<String> get supportedLanguages =>
      Set<String>.unmodifiable(_languages.keys);

  static List<CodeToken> _tokenize(String source, CodeLanguage language) {
    switch (language.flavor) {
      case CodeFlavor.markup:
        return _tokenizeMarkup(source);
      case CodeFlavor.style:
        return _tokenizeStyle(source);
      case CodeFlavor.cLike:
      case CodeFlavor.python:
      case CodeFlavor.json:
      case CodeFlavor.yaml:
      case CodeFlavor.shell:
      case CodeFlavor.query:
        return _tokenizeGeneric(source, language);
    }
  }

  /// Walks a source text that is made of comments, strings, numbers and
  /// words.
  static List<CodeToken> _tokenizeGeneric(
    String source,
    CodeLanguage language,
  ) {
    final builder = _TokenBuilder();
    var index = 0;
    final length = source.length;

    while (index < length) {
      final char = source[index];

      final commentEnd = _matchComment(source, index, language);
      if (commentEnd != null) {
        builder.add(CodeTokenKind.comment, source.substring(index, commentEnd));
        index = commentEnd;
        continue;
      }

      final stringEnd = _matchString(source, index, language);
      if (stringEnd != null) {
        final kind = _isKeyString(source, stringEnd, language)
            ? CodeTokenKind.attribute
            : CodeTokenKind.string;
        builder.add(kind, source.substring(index, stringEnd));
        index = stringEnd;
        continue;
      }

      if (language.flavor == CodeFlavor.shell && char == r'$') {
        final variableEnd = _matchShellVariable(source, index);
        if (variableEnd != null) {
          builder.add(
            CodeTokenKind.variable,
            source.substring(index, variableEnd),
          );
          index = variableEnd;
          continue;
        }
      }

      if (_isDigit(char)) {
        final numberEnd = _matchNumber(source, index);
        builder.add(CodeTokenKind.number, source.substring(index, numberEnd));
        index = numberEnd;
        continue;
      }

      if (_isIdentifierStart(char)) {
        final wordEnd = _matchIdentifier(source, index);
        final word = source.substring(index, wordEnd);
        final kind = _classifyWord(word, wordEnd, source, language);
        builder.add(kind, word);
        index = wordEnd;
        continue;
      }

      builder.addPlain(char);
      index++;
    }

    return builder.build();
  }

  /// The kind of a word, based on the vocabulary of the language.
  static CodeTokenKind _classifyWord(
    String word,
    int wordEnd,
    String source,
    CodeLanguage language,
  ) {
    final lookup = language.caseSensitive ? word : word.toLowerCase();

    if (language.keywords.contains(lookup)) return CodeTokenKind.keyword;
    if (language.types.contains(lookup)) return CodeTokenKind.type;
    if (language.builtins.contains(lookup)) return CodeTokenKind.builtin;

    // A word in front of a colon is a key in the languages that have them.
    if (language.flavor == CodeFlavor.yaml &&
        _isFollowedBy(source, wordEnd, ':')) {
      return CodeTokenKind.attribute;
    }

    // A word that is called is a function.
    if (_isFollowedBy(source, wordEnd, '(')) return CodeTokenKind.function;

    return CodeTokenKind.plain;
  }

  /// Finds the end of a comment, if a comment starts at [index].
  static int? _matchComment(String source, int index, CodeLanguage language) {
    switch (language.flavor) {
      case CodeFlavor.cLike:
        if (source.startsWith('//', index)) {
          final end = source.indexOf('\n', index);
          return end == -1 ? source.length : end;
        }
        if (source.startsWith('/*', index)) {
          final end = source.indexOf('*/', index + 2);
          return end == -1 ? source.length : end + 2;
        }
        return null;
      case CodeFlavor.python:
        if (source[index] == '#') {
          final end = source.indexOf('\n', index);
          return end == -1 ? source.length : end;
        }
        return null;
      case CodeFlavor.json:
        // Only the comment flavour of JSON allows comments.
        if (source.startsWith('//', index)) {
          final end = source.indexOf('\n', index);
          return end == -1 ? source.length : end;
        }
        return null;
      case CodeFlavor.yaml:
        if (source[index] == '#' && _startsAComment(source, index)) {
          final end = source.indexOf('\n', index);
          return end == -1 ? source.length : end;
        }
        return null;
      case CodeFlavor.shell:
        if (source[index] == '#' && _startsAComment(source, index)) {
          final end = source.indexOf('\n', index);
          return end == -1 ? source.length : end;
        }
        return null;
      case CodeFlavor.query:
        if (source.startsWith('--', index)) {
          final end = source.indexOf('\n', index);
          return end == -1 ? source.length : end;
        }
        if (source.startsWith('/*', index)) {
          final end = source.indexOf('*/', index + 2);
          return end == -1 ? source.length : end + 2;
        }
        return null;
      case CodeFlavor.markup:
      case CodeFlavor.style:
        return null;
    }
  }

  /// Whether the character at [index] starts a comment.
  ///
  /// A hash only starts a comment when it stands on its own, so a value
  /// like `a#b` keeps its meaning.
  static bool _startsAComment(String source, int index) {
    if (index == 0) return true;

    final previous = source[index - 1];
    if (previous == ' ' || previous == '\t' || previous == '\n') return true;

    // In a shell, a hash also starts a comment after a command separator.
    return previous == ';' ||
        previous == '&' ||
        previous == '|' ||
        previous == '(';
  }

  /// Finds the end of a string, if a string starts at [index].
  static int? _matchString(String source, int index, CodeLanguage language) {
    final quote = source[index];

    final isQuote =
        quote == '"' ||
        quote == "'" ||
        (quote == '`' && language.backtickStrings);
    if (!isQuote) return null;

    // Python and the languages that copy it allow a block of text in three
    // quotes.
    if (language.flavor == CodeFlavor.python &&
        source.startsWith(quote * 3, index)) {
      final end = source.indexOf(quote * 3, index + 3);
      return end == -1 ? source.length : end + 3;
    }

    // A single quoted string of a shell holds nothing but the text.
    final escapes = language.flavor != CodeFlavor.shell || quote != "'";

    var cursor = index + 1;
    while (cursor < source.length) {
      final char = source[cursor];

      if (escapes && char == r'\') {
        // A trailing backslash would push the cursor past the end and make
        // the caller's substring throw a RangeError.
        cursor = cursor + 2 > source.length ? source.length : cursor + 2;
        continue;
      }

      if (char == quote) return cursor + 1;

      // A string that is not closed ends with the line, so the rest of the
      // file is not swallowed.
      if (char == '\n' && language.flavor != CodeFlavor.python) break;

      cursor++;
    }

    return cursor;
  }

  /// Whether the string that ends at [end] is a key.
  static bool _isKeyString(String source, int end, CodeLanguage language) {
    if (language.flavor != CodeFlavor.json) return false;
    return _isFollowedBy(source, end, ':');
  }

  /// Finds the end of a shell variable.
  static int? _matchShellVariable(String source, int index) {
    var cursor = index + 1;

    if (cursor < source.length && source[cursor] == '{') {
      final end = source.indexOf('}', cursor);
      if (end == -1) return null;
      return end + 1;
    }

    final start = cursor;
    while (cursor < source.length && _isIdentifierPart(source[cursor])) {
      cursor++;
    }

    if (cursor == start) return null;
    return cursor;
  }

  /// Finds the end of a number.
  static int _matchNumber(String source, int index) {
    var cursor = index;
    final length = source.length;

    if (source.startsWith('0x', index) || source.startsWith('0X', index)) {
      cursor += 2;
      while (cursor < length && _isHexDigit(source[cursor])) {
        cursor++;
      }
      return cursor;
    }

    while (cursor < length && _isDigit(source[cursor])) {
      cursor++;
    }

    if (cursor < length &&
        source[cursor] == '.' &&
        cursor + 1 < length &&
        _isDigit(source[cursor + 1])) {
      cursor++;
      while (cursor < length && _isDigit(source[cursor])) {
        cursor++;
      }
    }

    // An exponent, as in `1e10`.
    if (cursor < length && (source[cursor] == 'e' || source[cursor] == 'E')) {
      var exponent = cursor + 1;
      if (exponent < length &&
          (source[exponent] == '+' || source[exponent] == '-')) {
        exponent++;
      }
      if (exponent < length && _isDigit(source[exponent])) {
        cursor = exponent;
        while (cursor < length && _isDigit(source[cursor])) {
          cursor++;
        }
      }
    }

    // A type suffix, as in `10L` or `1.5f`.
    if (cursor < length && 'uUlLfFdDmM'.contains(source[cursor])) {
      cursor++;
    }

    return cursor;
  }

  /// Finds the end of a word.
  static int _matchIdentifier(String source, int index) {
    var cursor = index;
    while (cursor < source.length && _isIdentifierPart(source[cursor])) {
      cursor++;
    }
    return cursor;
  }

  /// Whether [char] starts a word.
  static bool _isIdentifierStart(String char) {
    return _isLetter(char) || char == '_' || char == r'$';
  }

  /// Whether [char] continues a word.
  static bool _isIdentifierPart(String char) {
    return _isLetter(char) || _isDigit(char) || char == '_' || char == r'$';
  }

  static bool _isLetter(String char) {
    final code = char.codeUnitAt(0);
    return (code >= 0x41 && code <= 0x5A) ||
        (code >= 0x61 && code <= 0x7A) ||
        code > 0x7F;
  }

  static bool _isDigit(String char) {
    final code = char.codeUnitAt(0);
    return code >= 0x30 && code <= 0x39;
  }

  /// Whether [char] is a space, a tab or a line break.
  static bool _isWhitespace(String char) {
    return char == ' ' || char == '\t' || char == '\n' || char == '\r';
  }

  static bool _isHexDigit(String char) {
    final code = char.codeUnitAt(0);
    return (code >= 0x30 && code <= 0x39) ||
        (code >= 0x41 && code <= 0x46) ||
        (code >= 0x61 && code <= 0x66);
  }

  /// Whether the character at [index] is [expected], ignoring the spaces in
  /// between.
  static bool _isFollowedBy(String source, int index, String expected) {
    var cursor = index;

    while (cursor < source.length &&
        (source[cursor] == ' ' || source[cursor] == '\t')) {
      cursor++;
    }

    return cursor < source.length && source[cursor] == expected;
  }

  /// Walks a markup text, where the tags carry the meaning.
  static List<CodeToken> _tokenizeMarkup(String source) {
    final builder = _TokenBuilder();
    var index = 0;
    final length = source.length;

    while (index < length) {
      if (source.startsWith('<!--', index)) {
        final end = source.indexOf('-->', index + 4);
        final stop = end == -1 ? length : end + 3;
        builder.add(CodeTokenKind.comment, source.substring(index, stop));
        index = stop;
        continue;
      }

      if (source[index] != '<') {
        builder.addPlain(source[index]);
        index++;
        continue;
      }

      // The name of the tag.
      var cursor = index + 1;
      while (cursor < length && _isIdentifierPart(source[cursor])) {
        cursor++;
      }

      if (cursor == index + 1) {
        // A lone angle bracket is text.
        builder.addPlain(source[index]);
        index++;
        continue;
      }

      builder.add(CodeTokenKind.tag, source.substring(index, cursor));
      index = cursor;

      // The attributes of the tag.
      while (index < length) {
        while (index < length && _isWhitespace(source[index])) {
          builder.addPlain(source[index]);
          index++;
        }

        if (index >= length) break;

        if (source.startsWith('/>', index)) {
          builder.addPlain('/>');
          index += 2;
          break;
        }

        if (source[index] == '>') {
          builder.addPlain('>');
          index++;
          break;
        }

        final nameEnd = _matchIdentifier(source, index);
        if (nameEnd == index) {
          builder.addPlain(source[index]);
          index++;
          continue;
        }

        builder.add(CodeTokenKind.attribute, source.substring(index, nameEnd));
        index = nameEnd;

        // The value of the attribute.
        var valueCursor = index;
        while (valueCursor < length && _isWhitespace(source[valueCursor])) {
          valueCursor++;
        }

        if (valueCursor < length && source[valueCursor] == '=') {
          builder.addPlain('=');
          index = valueCursor + 1;

          while (index < length && _isWhitespace(source[index])) {
            builder.addPlain(source[index]);
            index++;
          }

          if (index < length &&
              (source[index] == '"' || source[index] == "'")) {
            final quote = source[index];
            final end = source.indexOf(quote, index + 1);
            final stop = end == -1 ? length : end + 1;
            builder.add(CodeTokenKind.string, source.substring(index, stop));
            index = stop;
          }
        }
      }
    }

    return builder.build();
  }

  /// Walks a style sheet, where the selectors, the properties and the values
  /// carry the meaning.
  static List<CodeToken> _tokenizeStyle(String source) {
    final builder = _TokenBuilder();
    var index = 0;
    final length = source.length;

    // Whether the text that is read is a selector or a declaration.
    var inBlock = false;

    while (index < length) {
      if (source.startsWith('/*', index)) {
        final end = source.indexOf('*/', index + 2);
        final stop = end == -1 ? length : end + 2;
        builder.add(CodeTokenKind.comment, source.substring(index, stop));
        index = stop;
        continue;
      }

      final char = source[index];

      if (char == '{') {
        builder.addPlain(char);
        inBlock = true;
        index++;
        continue;
      }

      if (char == '}') {
        builder.addPlain(char);
        inBlock = false;
        index++;
        continue;
      }

      if (char == '@') {
        final end = _matchIdentifier(source, index + 1);
        builder.add(CodeTokenKind.keyword, source.substring(index, end));
        index = end;
        continue;
      }

      if (!inBlock) {
        builder.add(CodeTokenKind.tag, char);
        index++;
        continue;
      }

      // Inside a block the text before the colon is the property.
      if (_isIdentifierStart(char) &&
          char != '-' &&
          char != '"' &&
          char != "'") {
        final end = _matchIdentifier(source, index);
        final word = source.substring(index, end);

        if (_isFollowedBy(source, end, ':')) {
          builder.add(CodeTokenKind.property, word);
        } else {
          builder.addPlain(word);
        }

        index = end;
        continue;
      }

      if (char == '-' && source.startsWith('--', index)) {
        final end = _matchIdentifier(source, index + 2);
        builder.add(CodeTokenKind.variable, source.substring(index, end));
        index = end;
        continue;
      }

      if (char == '"' || char == "'") {
        final end = source.indexOf(char, index + 1);
        final stop = end == -1 ? length : end + 1;
        builder.add(CodeTokenKind.string, source.substring(index, stop));
        index = stop;
        continue;
      }

      if (_isDigit(char)) {
        final end = _matchNumber(source, index);
        builder.add(CodeTokenKind.number, source.substring(index, end));
        index = end;
        continue;
      }

      builder.addPlain(char);
      index++;
    }

    return builder.build();
  }
}

/// The languages the highlighter knows, with the words of each of them.
const Map<String, CodeLanguage> _languages = {
  'dart': CodeLanguage(
    flavor: CodeFlavor.cLike,
    keywords: {
      'abstract',
      'as',
      'assert',
      'async',
      'await',
      'break',
      'case',
      'catch',
      'class',
      'const',
      'continue',
      'covariant',
      'default',
      'deferred',
      'do',
      'dynamic',
      'else',
      'enum',
      'export',
      'extends',
      'extension',
      'external',
      'factory',
      'false',
      'final',
      'finally',
      'for',
      'get',
      'hide',
      'if',
      'implements',
      'import',
      'in',
      'interface',
      'is',
      'late',
      'library',
      'mixin',
      'new',
      'null',
      'on',
      'operator',
      'part',
      'required',
      'rethrow',
      'return',
      'sealed',
      'set',
      'show',
      'static',
      'super',
      'switch',
      'sync',
      'this',
      'throw',
      'true',
      'try',
      'typedef',
      'var',
      'void',
      'while',
      'with',
      'yield',
    },
    types: {
      'bool',
      'double',
      'int',
      'num',
      'String',
      'List',
      'Map',
      'Set',
      'Iterable',
      'Future',
      'Stream',
      'Object',
      'Never',
      'Record',
    },
    builtins: {'print', 'main', 'toString', 'length', 'add', 'map', 'where'},
  ),
  'javascript': CodeLanguage(
    flavor: CodeFlavor.cLike,
    keywords: {
      'async',
      'await',
      'break',
      'case',
      'catch',
      'class',
      'const',
      'continue',
      'debugger',
      'default',
      'delete',
      'do',
      'else',
      'export',
      'extends',
      'finally',
      'for',
      'function',
      'get',
      'if',
      'import',
      'in',
      'instanceof',
      'let',
      'new',
      'of',
      'return',
      'set',
      'static',
      'super',
      'switch',
      'this',
      'throw',
      'try',
      'typeof',
      'var',
      'void',
      'while',
      'with',
      'yield',
    },
    types: {
      'Array',
      'Boolean',
      'Date',
      'Error',
      'Function',
      'JSON',
      'Map',
      'Math',
      'Number',
      'Object',
      'Promise',
      'RegExp',
      'Set',
      'String',
      'Symbol',
      'WeakMap',
      'WeakSet',
      'bigint',
    },
    builtins: {
      'console',
      'document',
      'window',
      'fetch',
      'setTimeout',
      'setInterval',
      'require',
      'module',
      'exports',
      'process',
      'globalThis',
      'parseInt',
      'parseFloat',
      'isNaN',
    },
    backtickStrings: true,
  ),
  'typescript': CodeLanguage(
    flavor: CodeFlavor.cLike,
    keywords: {
      'abstract',
      'any',
      'as',
      'async',
      'await',
      'break',
      'case',
      'catch',
      'class',
      'const',
      'continue',
      'declare',
      'default',
      'delete',
      'do',
      'else',
      'enum',
      'export',
      'extends',
      'false',
      'finally',
      'for',
      'function',
      'get',
      'if',
      'implements',
      'import',
      'in',
      'infer',
      'instanceof',
      'interface',
      'is',
      'keyof',
      'let',
      'namespace',
      'never',
      'new',
      'null',
      'of',
      'private',
      'protected',
      'public',
      'readonly',
      'return',
      'set',
      'static',
      'super',
      'switch',
      'this',
      'throw',
      'true',
      'try',
      'type',
      'unknown',
      'var',
      'void',
      'while',
      'yield',
    },
    types: {
      'Array',
      'Boolean',
      'Date',
      'Error',
      'Function',
      'JSON',
      'Map',
      'Math',
      'Number',
      'Object',
      'Promise',
      'RegExp',
      'Set',
      'String',
      'Symbol',
      'bigint',
      'boolean',
      'number',
      'object',
      'string',
      'symbol',
    },
    builtins: {
      'console',
      'document',
      'window',
      'fetch',
      'setTimeout',
      'setInterval',
      'require',
      'process',
    },
    backtickStrings: true,
  ),
  'java': CodeLanguage(
    flavor: CodeFlavor.cLike,
    keywords: {
      'abstract',
      'assert',
      'break',
      'case',
      'catch',
      'class',
      'const',
      'continue',
      'default',
      'do',
      'else',
      'enum',
      'extends',
      'final',
      'finally',
      'for',
      'goto',
      'if',
      'implements',
      'import',
      'instanceof',
      'interface',
      'native',
      'new',
      'package',
      'private',
      'protected',
      'public',
      'record',
      'return',
      'sealed',
      'static',
      'strictfp',
      'super',
      'switch',
      'synchronized',
      'this',
      'throw',
      'throws',
      'transient',
      'try',
      'var',
      'volatile',
      'while',
      'yield',
    },
    types: {
      'boolean',
      'byte',
      'char',
      'double',
      'float',
      'int',
      'long',
      'short',
      'String',
      'Object',
      'List',
      'Map',
      'Set',
      'Integer',
      'Long',
      'Double',
      'Boolean',
      'void',
    },
    builtins: {'System', 'StringBuilder', 'Arrays', 'Collections', 'Math'},
  ),
  'kotlin': CodeLanguage(
    flavor: CodeFlavor.cLike,
    keywords: {
      'abstract',
      'actual',
      'annotation',
      'as',
      'break',
      'by',
      'catch',
      'class',
      'companion',
      'const',
      'constructor',
      'continue',
      'crossinline',
      'data',
      'delegate',
      'do',
      'else',
      'enum',
      'expect',
      'external',
      'false',
      'field',
      'file',
      'final',
      'finally',
      'for',
      'fun',
      'get',
      'if',
      'import',
      'in',
      'init',
      'inline',
      'inner',
      'interface',
      'internal',
      'is',
      'lateinit',
      'noinline',
      'object',
      'open',
      'operator',
      'out',
      'override',
      'package',
      'param',
      'private',
      'property',
      'protected',
      'public',
      'receiver',
      'reified',
      'return',
      'sealed',
      'set',
      'setparam',
      'super',
      'suspend',
      'tailrec',
      'this',
      'throw',
      'true',
      'try',
      'typealias',
      'typeof',
      'val',
      'var',
      'vararg',
      'when',
      'where',
      'while',
    },
    types: {
      'Any',
      'Boolean',
      'Byte',
      'Char',
      'Double',
      'Float',
      'Int',
      'Long',
      'Nothing',
      'Short',
      'String',
      'Unit',
      'List',
      'Map',
      'Set',
    },
    builtins: {'println', 'print', 'listOf', 'mapOf', 'setOf', 'mutableListOf'},
  ),
  'swift': CodeLanguage(
    flavor: CodeFlavor.cLike,
    keywords: {
      'any',
      'as',
      'associatedtype',
      'async',
      'await',
      'break',
      'case',
      'catch',
      'class',
      'continue',
      'default',
      'defer',
      'deinit',
      'do',
      'else',
      'enum',
      'extension',
      'fallthrough',
      'false',
      'fileprivate',
      'for',
      'func',
      'get',
      'guard',
      'if',
      'import',
      'in',
      'init',
      'inout',
      'internal',
      'is',
      'let',
      'nil',
      'open',
      'operator',
      'private',
      'protocol',
      'public',
      'repeat',
      'rethrows',
      'return',
      'self',
      'set',
      'static',
      'struct',
      'subscript',
      'super',
      'switch',
      'throw',
      'throws',
      'true',
      'try',
      'typealias',
      'var',
      'where',
      'while',
    },
    types: {
      'Int',
      'Double',
      'Float',
      'String',
      'Bool',
      'Character',
      'Array',
      'Dictionary',
      'Set',
      'Optional',
      'Result',
      'Any',
      'AnyObject',
    },
    builtins: {'print', 'assert', 'precondition', 'map', 'filter', 'reduce'},
  ),
  'c': CodeLanguage(
    flavor: CodeFlavor.cLike,
    keywords: {
      'auto',
      'break',
      'case',
      'const',
      'continue',
      'default',
      'do',
      'else',
      'enum',
      'extern',
      'for',
      'goto',
      'if',
      'inline',
      'register',
      'restrict',
      'return',
      'sizeof',
      'static',
      'struct',
      'switch',
      'typedef',
      'union',
      'volatile',
      'while',
    },
    types: {
      'char',
      'double',
      'float',
      'int',
      'long',
      'short',
      'signed',
      'unsigned',
      'void',
      'bool',
      'size_t',
      'uint8_t',
      'int8_t',
      'uint16_t',
      'int16_t',
      'uint32_t',
      'int32_t',
      'uint64_t',
      'int64_t',
      'FILE',
    },
    builtins: {
      'printf',
      'scanf',
      'malloc',
      'calloc',
      'realloc',
      'free',
      'memcpy',
      'strlen',
      'strcpy',
      'fopen',
      'fclose',
    },
  ),
  'cpp': CodeLanguage(
    flavor: CodeFlavor.cLike,
    keywords: {
      'alignas',
      'auto',
      'break',
      'case',
      'catch',
      'class',
      'const',
      'constexpr',
      'continue',
      'default',
      'delete',
      'do',
      'else',
      'explicit',
      'export',
      'extern',
      'false',
      'for',
      'friend',
      'goto',
      'if',
      'inline',
      'mutable',
      'namespace',
      'new',
      'noexcept',
      'nullptr',
      'operator',
      'override',
      'private',
      'protected',
      'public',
      'return',
      'sizeof',
      'static',
      'static_cast',
      'dynamic_cast',
      'const_cast',
      'reinterpret_cast',
      'struct',
      'switch',
      'template',
      'this',
      'throw',
      'try',
      'true',
      'typedef',
      'typename',
      'union',
      'using',
      'virtual',
      'volatile',
      'while',
    },
    types: {
      'bool',
      'char',
      'double',
      'float',
      'int',
      'long',
      'short',
      'signed',
      'unsigned',
      'void',
      'wchar_t',
      'char16_t',
      'char32_t',
      'size_t',
      'string',
      'vector',
      'map',
      'set',
      'list',
      'deque',
      'pair',
      'shared_ptr',
      'unique_ptr',
    },
    builtins: {'cout', 'cin', 'endl', 'std', 'printf', 'malloc', 'free'},
  ),
  'csharp': CodeLanguage(
    flavor: CodeFlavor.cLike,
    keywords: {
      'abstract',
      'as',
      'base',
      'break',
      'case',
      'catch',
      'checked',
      'class',
      'const',
      'continue',
      'default',
      'delegate',
      'do',
      'else',
      'enum',
      'event',
      'explicit',
      'extern',
      'false',
      'finally',
      'fixed',
      'for',
      'foreach',
      'goto',
      'if',
      'implicit',
      'in',
      'interface',
      'internal',
      'is',
      'lock',
      'namespace',
      'new',
      'null',
      'operator',
      'out',
      'override',
      'params',
      'private',
      'protected',
      'public',
      'readonly',
      'record',
      'ref',
      'return',
      'sealed',
      'sizeof',
      'stackalloc',
      'static',
      'struct',
      'switch',
      'this',
      'throw',
      'true',
      'try',
      'typeof',
      'unchecked',
      'unsafe',
      'using',
      'var',
      'virtual',
      'void',
      'volatile',
      'while',
    },
    types: {
      'bool',
      'byte',
      'char',
      'decimal',
      'double',
      'float',
      'int',
      'long',
      'object',
      'sbyte',
      'short',
      'string',
      'uint',
      'ulong',
      'ushort',
      'List',
      'Dictionary',
      'Task',
      'IEnumerable',
      'var',
    },
    builtins: {'Console', 'Math', 'String', 'Convert', 'File', 'Directory'},
  ),
  'go': CodeLanguage(
    flavor: CodeFlavor.cLike,
    keywords: {
      'break',
      'case',
      'chan',
      'const',
      'continue',
      'default',
      'defer',
      'else',
      'fallthrough',
      'for',
      'func',
      'go',
      'goto',
      'if',
      'import',
      'interface',
      'map',
      'package',
      'range',
      'return',
      'select',
      'struct',
      'switch',
      'type',
      'var',
    },
    types: {
      'bool',
      'byte',
      'complex64',
      'complex128',
      'error',
      'float32',
      'float64',
      'int',
      'int8',
      'int16',
      'int32',
      'int64',
      'rune',
      'string',
      'uint',
      'uint8',
      'uint16',
      'uint32',
      'uint64',
      'uintptr',
      'any',
    },
    builtins: {
      'append',
      'cap',
      'close',
      'copy',
      'delete',
      'len',
      'make',
      'new',
      'panic',
      'print',
      'println',
      'recover',
      'fmt',
    },
  ),
  'rust': CodeLanguage(
    flavor: CodeFlavor.cLike,
    keywords: {
      'as',
      'async',
      'await',
      'break',
      'const',
      'continue',
      'crate',
      'dyn',
      'else',
      'enum',
      'extern',
      'false',
      'fn',
      'for',
      'if',
      'impl',
      'in',
      'let',
      'loop',
      'match',
      'mod',
      'move',
      'mut',
      'pub',
      'ref',
      'return',
      'self',
      'Self',
      'static',
      'struct',
      'super',
      'trait',
      'true',
      'type',
      'unsafe',
      'use',
      'where',
      'while',
      'union',
    },
    types: {
      'bool',
      'char',
      'f32',
      'f64',
      'i8',
      'i16',
      'i32',
      'i64',
      'i128',
      'isize',
      'str',
      'u8',
      'u16',
      'u32',
      'u64',
      'u128',
      'usize',
      'String',
      'Vec',
      'Option',
      'Result',
      'Box',
      'HashMap',
    },
    builtins: {
      'println',
      'print',
      'format',
      'panic',
      'assert',
      'assert_eq',
      'vec',
      'Some',
      'None',
      'Ok',
      'Err',
    },
  ),
  'php': CodeLanguage(
    flavor: CodeFlavor.cLike,
    keywords: {
      'abstract',
      'and',
      'array',
      'as',
      'break',
      'callable',
      'case',
      'catch',
      'class',
      'clone',
      'const',
      'continue',
      'declare',
      'default',
      'do',
      'echo',
      'else',
      'elseif',
      'empty',
      'extends',
      'final',
      'finally',
      'fn',
      'for',
      'foreach',
      'function',
      'global',
      'goto',
      'if',
      'implements',
      'include',
      'instanceof',
      'insteadof',
      'interface',
      'isset',
      'list',
      'match',
      'namespace',
      'new',
      'or',
      'print',
      'private',
      'protected',
      'public',
      'readonly',
      'require',
      'return',
      'static',
      'switch',
      'throw',
      'trait',
      'try',
      'unset',
      'use',
      'var',
      'while',
      'xor',
      'yield',
    },
    types: {
      'int',
      'float',
      'string',
      'bool',
      'array',
      'object',
      'mixed',
      'void',
      'iterable',
      'callable',
      'self',
      'parent',
    },
    builtins: {
      'count',
      'array_map',
      'array_filter',
      'strlen',
      'str_replace',
      'var_dump',
      'print_r',
      'json_encode',
      'json_decode',
      'isset',
      'unset',
    },
  ),
  'scala': CodeLanguage(
    flavor: CodeFlavor.cLike,
    keywords: {
      'abstract',
      'case',
      'catch',
      'class',
      'def',
      'do',
      'else',
      'extends',
      'false',
      'final',
      'finally',
      'for',
      'forSome',
      'if',
      'implicit',
      'import',
      'lazy',
      'match',
      'new',
      'null',
      'object',
      'override',
      'package',
      'private',
      'protected',
      'return',
      'sealed',
      'super',
      'this',
      'throw',
      'trait',
      'try',
      'true',
      'type',
      'val',
      'var',
      'while',
      'with',
      'yield',
    },
    types: {
      'Any',
      'AnyRef',
      'AnyVal',
      'Int',
      'Long',
      'Double',
      'Float',
      'Boolean',
      'String',
      'Unit',
      'List',
      'Map',
      'Set',
      'Option',
      'Seq',
    },
    builtins: {'println', 'print', 'map', 'filter', 'fold', 'List', 'Vector'},
  ),
  'objective-c': CodeLanguage(
    flavor: CodeFlavor.cLike,
    keywords: {
      'auto',
      'break',
      'case',
      'char',
      'const',
      'continue',
      'default',
      'do',
      'double',
      'else',
      'enum',
      'extern',
      'for',
      'goto',
      'if',
      'int',
      'long',
      'return',
      'short',
      'signed',
      'sizeof',
      'static',
      'struct',
      'switch',
      'typedef',
      'union',
      'unsigned',
      'void',
      'volatile',
      'while',
      'id',
      'instancetype',
      'SEL',
      'IMP',
      'BOOL',
      'nil',
      'YES',
      'NO',
      'self',
      'super',
      'in',
      'out',
      'inout',
      'bycopy',
      'byref',
      'oneway',
    },
    types: {'Class', 'id', 'NSString', 'NSArray', 'NSDictionary', 'NSInteger'},
    builtins: {'NSLog', 'NSString', 'description', 'alloc', 'init'},
  ),
  'python': CodeLanguage(
    flavor: CodeFlavor.python,
    keywords: {
      'and',
      'as',
      'assert',
      'async',
      'await',
      'break',
      'case',
      'class',
      'continue',
      'def',
      'del',
      'elif',
      'else',
      'except',
      'finally',
      'for',
      'from',
      'global',
      'if',
      'import',
      'in',
      'is',
      'lambda',
      'match',
      'nonlocal',
      'not',
      'or',
      'pass',
      'raise',
      'return',
      'try',
      'while',
      'with',
      'yield',
      'None',
      'True',
      'False',
      'self',
      'cls',
    },
    types: {
      'bool',
      'bytes',
      'complex',
      'dict',
      'float',
      'frozenset',
      'int',
      'list',
      'memoryview',
      'object',
      'set',
      'str',
      'tuple',
      'type',
      'bytearray',
    },
    builtins: {
      'abs',
      'all',
      'any',
      'enumerate',
      'filter',
      'format',
      'getattr',
      'hasattr',
      'input',
      'isinstance',
      'len',
      'map',
      'max',
      'min',
      'next',
      'open',
      'print',
      'range',
      'repr',
      'reversed',
      'round',
      'sorted',
      'sum',
      'super',
      'zip',
      'Exception',
      'ValueError',
      'TypeError',
      'KeyError',
      'IndexError',
    },
  ),
  'ruby': CodeLanguage(
    flavor: CodeFlavor.python,
    keywords: {
      'alias',
      'and',
      'begin',
      'break',
      'case',
      'class',
      'def',
      'defined?',
      'do',
      'else',
      'elsif',
      'end',
      'ensure',
      'false',
      'for',
      'if',
      'in',
      'module',
      'next',
      'nil',
      'not',
      'or',
      'redo',
      'rescue',
      'retry',
      'return',
      'self',
      'super',
      'then',
      'true',
      'undef',
      'unless',
      'until',
      'when',
      'while',
      'yield',
      'require',
      'attr_accessor',
      'puts',
    },
    types: {
      'String',
      'Integer',
      'Float',
      'Array',
      'Hash',
      'Symbol',
      'Range',
      'Proc',
      'Class',
      'Module',
      'Object',
      'Boolean',
      'Regexp',
    },
    builtins: {
      'print',
      'p',
      'require',
      'require_relative',
      'raise',
      'loop',
      'lambda',
      'proc',
      'include',
      'extend',
      'new',
      'each',
      'map',
      'select',
    },
  ),
  'json': CodeLanguage(
    flavor: CodeFlavor.json,
    keywords: {'true', 'false', 'null'},
  ),
  'yaml': CodeLanguage(
    flavor: CodeFlavor.yaml,
    keywords: {'true', 'false', 'null', 'yes', 'no', 'on', 'off'},
  ),
  'shell': CodeLanguage(
    flavor: CodeFlavor.shell,
    keywords: {
      'if',
      'then',
      'else',
      'elif',
      'fi',
      'for',
      'while',
      'until',
      'do',
      'done',
      'case',
      'esac',
      'function',
      'in',
      'select',
      'time',
      'return',
      'break',
      'continue',
      'local',
      'export',
      'readonly',
      'declare',
      'typeset',
      'shift',
      'source',
      'alias',
      'unset',
      'trap',
      'eval',
      'exec',
      'exit',
    },
    types: {},
    builtins: {
      'ls',
      'cd',
      'pwd',
      'cp',
      'mv',
      'rm',
      'mkdir',
      'rmdir',
      'touch',
      'cat',
      'head',
      'tail',
      'grep',
      'sed',
      'awk',
      'cut',
      'sort',
      'uniq',
      'wc',
      'find',
      'xargs',
      'tar',
      'gzip',
      'zip',
      'curl',
      'wget',
      'ssh',
      'scp',
      'rsync',
      'git',
      'npm',
      'yarn',
      'pnpm',
      'flutter',
      'dart',
      'python',
      'python3',
      'node',
      'java',
      'go',
      'cargo',
      'make',
      'cmake',
      'docker',
      'kubectl',
      'sudo',
      'chmod',
      'chown',
      'kill',
      'ps',
      'top',
      'echo',
      'printf',
      'read',
      'test',
      'which',
      'ping',
      'df',
      'du',
      'date',
      'env',
      'history',
      'jobs',
      'sleep',
      'mktemp',
      'base64',
      'sha256sum',
      'systemctl',
      'journalctl',
      'mysql',
      'psql',
      'pip',
      'brew',
      'pytest',
    },
  ),
  'html': CodeLanguage(flavor: CodeFlavor.markup),
  'xml': CodeLanguage(flavor: CodeFlavor.markup),
  'svg': CodeLanguage(flavor: CodeFlavor.markup),
  'vue': CodeLanguage(flavor: CodeFlavor.markup),
  'css': CodeLanguage(
    flavor: CodeFlavor.style,
    keywords: {
      'media',
      'import',
      'charset',
      'supports',
      'keyframes',
      'font-face',
      'namespace',
      'layer',
      'container',
      'property',
      'page',
    },
    types: {
      'none',
      'inherit',
      'initial',
      'unset',
      'auto',
      'block',
      'flex',
      'grid',
      'absolute',
      'relative',
      'fixed',
      'sticky',
      'hidden',
      'visible',
      'center',
      'bold',
      'normal',
      'pointer',
      'solid',
      'dashed',
      'dotted',
    },
  ),
  'scss': CodeLanguage(
    flavor: CodeFlavor.style,
    keywords: {
      'media',
      'import',
      'charset',
      'supports',
      'keyframes',
      'font-face',
      'mixin',
      'include',
      'extend',
      'function',
      'return',
      'if',
      'else',
      'each',
      'for',
      'while',
      'use',
      'forward',
    },
    types: {'none', 'inherit', 'initial', 'unset', 'auto'},
  ),
  'sql': CodeLanguage(
    flavor: CodeFlavor.query,
    keywords: {
      'select',
      'from',
      'where',
      'insert',
      'into',
      'values',
      'update',
      'set',
      'delete',
      'create',
      'table',
      'alter',
      'drop',
      'index',
      'view',
      'join',
      'inner',
      'left',
      'right',
      'full',
      'outer',
      'on',
      'group',
      'by',
      'order',
      'having',
      'limit',
      'offset',
      'union',
      'all',
      'distinct',
      'as',
      'and',
      'or',
      'not',
      'null',
      'is',
      'in',
      'like',
      'between',
      'exists',
      'case',
      'when',
      'then',
      'else',
      'end',
      'primary',
      'key',
      'foreign',
      'references',
      'constraint',
      'default',
      'unique',
      'check',
      'with',
      'returning',
      'begin',
      'commit',
      'rollback',
      'transaction',
      'cascade',
      'using',
      'explain',
      'analyze',
      'grant',
      'revoke',
      'count',
      'sum',
      'avg',
      'min',
      'max',
    },
    caseSensitive: false,
  ),
};
