import 'package:reins/Utils/message_language.dart';

/// The prompts that ask the model for a chat title.
///
/// The task itself is described in English, because an instruction is
/// understood in every language. The language the title has to be written in
/// is a separate part of the prompt: it carries the examples in that
/// language, and the examples are what the model copies most reliably.
class GenerateTitleConstants {
  /// The part of the system prompt that does not depend on the language.
  static const String _systemPromptBase =
      "You are a title generator for a chat application. Your task is to create a concise and descriptive title based on the user's first message in a chat. The title should capture the main topic or intent of the message while being engaging and informative. Avoid generic titles like 'Chat' or 'Conversation.' Keep the title short.";

  /// The part of the user prompt that does not depend on the language.
  static const String _promptBase =
      "You are a title generator for a chat application. Create a concise and descriptive title based on the user's first message. Respond with the title only—do not include any additional words, explanations, or phrases. Keep the title short and capture the main topic of the message.";

  /// The instruction and the examples per language.
  static const Map<MessageLanguage, String> _languageSections = {
    MessageLanguage.english:
        "Write the title in English, no more than 5 words. Examples: "
        "Input: 'What's the weather in Paris?' → Output: 'Weather in Paris' "
        "Input: 'Tell me a story about a dragon.' → Output: 'Dragon Story' "
        "Input: 'Plan a trip to Italy.' → Output: 'Italy Trip Plan'",
    MessageLanguage.chinese:
        '请用简体中文写标题，不超过 15 个字。示例：'
        '输入「今天天气怎么样？」→ 输出「今日天气」'
        '输入「讲个关于龙的故事。」→ 输出「龙的传说」'
        '输入「帮我规划意大利旅行。」→ 输出「意大利旅行计划」',
    MessageLanguage.french:
        'Écrivez le titre en français, en 5 mots au maximum. Exemples : '
        "Entrée : « Quel temps fait-il à Paris ? » → Sortie : « Temps à Paris » "
        "Entrée : « Raconte-moi une histoire de dragon. » → Sortie : « Histoire de dragon » "
        "Entrée : « Planifie un voyage en Italie. » → Sortie : « Voyage en Italie »",
    MessageLanguage.portuguese:
        'Escreva o título em português, com no máximo 5 palavras. Exemplos: '
        "Entrada: 'Como está o tempo em Paris?' → Saída: 'Tempo em Paris' "
        "Entrada: 'Conte-me uma história de dragão.' → Saída: 'História do Dragão' "
        "Entrada: 'Planeje uma viagem à Itália.' → Saída: 'Viagem à Itália'",
    MessageLanguage.indonesian:
        'Tulis judul dalam Bahasa Indonesia, maksimal 5 kata. Contoh: '
        "Masukan: 'Bagaimana cuaca di Paris?' → Keluaran: 'Cuaca di Paris' "
        "Masukan: 'Ceritakan kisah naga.' → Keluaran: 'Kisah Naga' "
        "Masukan: 'Rencanakan perjalanan ke Italia.' → Keluaran: 'Perjalanan ke Italia'",
    MessageLanguage.turkish:
        'Başlığı Türkçe yaz, en fazla 5 kelime. Örnekler: '
        "Girdi: 'Paris'te hava nasıl?' → Çıktı: 'Paris Hava Durumu' "
        "Girdi: 'Ejderha hikâyesi anlat.' → Çıktı: 'Ejderha Hikâyesi' "
        "Girdi: 'İtalya seyahati planla.' → Çıktı: 'İtalya Seyahati'",
  };

  /// The instruction used when the language of the message is unknown.
  static const String _sameLanguageSection =
      'Write the title in the same language as the message above.';

  /// The system prompt for a title written in [language].
  static String systemPromptFor(MessageLanguage language) {
    return '$_systemPromptBase\n\n${_sectionFor(language)}';
  }

  /// The user prompt for a title written in [language].
  ///
  /// The first message is appended to it.
  static String promptFor(MessageLanguage language) {
    return '$_promptBase\n\n${_sectionFor(language)}\n\n'
        'Now generate a title for this message: ';
  }

  static String _sectionFor(MessageLanguage language) {
    return _languageSections[language] ?? _sameLanguageSection;
  }

  /// Whether [systemPrompt] belongs to a title request.
  ///
  /// The title request is the only one that is sent with the system prompt
  /// of this class, so it is told apart from a chat request by it.
  static bool isTitlePrompt(String? systemPrompt) {
    return systemPrompt != null && systemPrompt.startsWith(_systemPromptBase);
  }
}
