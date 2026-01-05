import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_ai_repository.dart';
import '../datasources/chat_ai_remote_data_source.dart';
import 'package:prueba2_petadopt/core/services/gemini_client.dart';

class ChatAIRepositoryImpl implements ChatAIRepository {
  ChatAIRepositoryImpl() : _ds = ChatAIRemoteDataSource(GeminiClient());

  final ChatAIRemoteDataSource _ds;

  @override
  Future<ChatMessage> sendMessage(String text, List<ChatMessage> history) {
    return _ds.sendMessage(text, history);
  }
}
