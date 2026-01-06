import '../entities/chat_message.dart';

abstract class ChatAIRepository {
  Future<List<ChatMessage>> loadHistory(String userId);
  Future<void> saveMessage(String userId, ChatMessage message);
  Future<ChatMessage> sendMessage(String text, List<ChatMessage> history);
}
