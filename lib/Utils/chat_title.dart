/// Builds a chat title out of the first message of a chat.
///
/// It is the fallback for the moment the model cannot supply a title: the
/// title then is the beginning of the message itself, which keeps it in the
/// language of the conversation instead of an English placeholder.
class ChatTitle {
  /// The number of characters a fallback title may have.
  static const int maxLength = 40;

  /// Builds a title out of [message].
  ///
  /// An empty message yields an empty title, which means there is nothing
  /// to fall back to.
  static String fromMessage(String message) {
    // The line breaks of a multi line message would break the layout of the
    // drawer entry, so they become spaces.
    var text = message.trim().replaceAll(RegExp(r'\s+'), ' ');

    // A leading heading marker is markup, not part of the title.
    text = text.replaceFirst(RegExp(r'^#{1,6}\s*'), '');

    if (text.isEmpty) return '';
    if (text.length <= maxLength) return text;

    var cut = text.substring(0, maxLength);

    // A title that ends in the middle of a word reads badly, so the cut
    // moves back to the last space. Texts without spaces (Chinese) keep
    // the full length.
    final lastSpace = cut.lastIndexOf(' ');
    if (lastSpace >= maxLength ~/ 2) {
      cut = cut.substring(0, lastSpace);
    }

    return '$cut…';
  }
}
