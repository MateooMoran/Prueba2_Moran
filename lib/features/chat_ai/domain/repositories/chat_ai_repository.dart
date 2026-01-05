import '../entities/chat_message.dart';

abstract class ChatAIRepository {
  Future<ChatMessage> sendMessage(String text, List<ChatMessage> history);
}
