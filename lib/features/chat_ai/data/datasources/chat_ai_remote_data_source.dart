import 'package:prueba2_petadopt/core/services/gemini_client.dart';
import '../../domain/entities/chat_message.dart';

class ChatAIRemoteDataSource {
  final GeminiClient client;

  ChatAIRemoteDataSource(this.client);

  Future<ChatMessage> sendMessage(String text, List<ChatMessage> history) async {
    final historyTexts = history.map((m) => m.text).toList();
    final reply = await client.sendMessage(text, history: historyTexts);
    return ChatMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      text: reply,
      fromUser: false,
    );
  }
}
