part of 'chat_ai_cubit.dart';

class ChatAIState extends Equatable {
  final List<ChatMessage> messages;
  final bool isLoading;
  final String? error;

  const ChatAIState({
    required this.messages,
    this.isLoading = false,
    this.error,
  });

  @override
  List<Object?> get props => [messages, isLoading, error];
}
