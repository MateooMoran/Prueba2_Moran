import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_ai_repository.dart';
import '../../data/repositories/chat_ai_repository_impl.dart';

part 'chat_ai_state.dart';

class ChatAICubit extends Cubit<ChatAIState> {
  ChatAICubit({ChatAIRepository? repository, required this.userId})
      : _repository = repository ?? ChatAIRepositoryImpl(),
        super(const ChatAIState(messages: [], isLoading: true)) {
    _loadHistory();
  }

  final ChatAIRepository _repository;
  final String userId;

  Future<void> _loadHistory() async {
    try {
      final history = await _repository.loadHistory(userId);
      emit(ChatAIState(messages: history, isLoading: false));
    } catch (e) {
      emit(ChatAIState(messages: const [], isLoading: false, error: e.toString()));
    }
  }

  Future<void> send(String text) async {
    final current = List<ChatMessage>.from(state.messages);
    final userMessage = ChatMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      text: text,
      fromUser: true,
    );
    current.add(userMessage);
    emit(ChatAIState(messages: current, isLoading: true));

    try {
      // Guardar mensaje del usuario
      await _repository.saveMessage(userId, userMessage);
      
      // Obtener respuesta de IA
      final reply = await _repository.sendMessage(text, current);
      current.add(reply);
      
      // Guardar respuesta de IA
      await _repository.saveMessage(userId, reply);
      
      emit(ChatAIState(messages: current, isLoading: false));
    } catch (e) {
      emit(ChatAIState(messages: current, isLoading: false, error: e.toString()));
    }
  }
}
