import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_ai_repository.dart';
import '../../data/repositories/chat_ai_repository_impl.dart';

part 'chat_ai_state.dart';

class ChatAICubit extends Cubit<ChatAIState> {
  ChatAICubit({ChatAIRepository? repository})
      : _repository = repository ?? ChatAIRepositoryImpl(),
        super(const ChatAIState(messages: []));

  final ChatAIRepository _repository;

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
      final reply = await _repository.sendMessage(text, current);
      current.add(reply);
      emit(ChatAIState(messages: current, isLoading: false));
    } catch (e) {
      emit(ChatAIState(messages: current, isLoading: false, error: e.toString()));
    }
  }
}
