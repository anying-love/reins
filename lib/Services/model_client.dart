import 'package:reins/Models/ai_model.dart';
import 'package:reins/Models/api_config.dart';
import 'package:reins/Models/chat.dart';
import 'package:reins/Models/chat_message.dart';

/// Transport abstraction over a model provider.
///
/// The rest of the app talks to this interface only, so the concrete API
/// dialect can be swapped without touching the chat flow.
abstract class ModelClient {
  /// The active connection settings.
  ApiConfig get config;

  /// Replaces the active settings, e.g. after the user saves new ones.
  set config(ApiConfig value);

  /// Lists the models the endpoint exposes.
  ///
  /// Throws an [ApiException] when the endpoint does not support model
  /// discovery or the request fails.
  Future<List<AiModel>> listModels();

  /// Streams a chat completion, yielding incremental message chunks.
  Stream<ChatMessage> chatStream(List<ChatMessage> messages, {required Chat chat});
}
