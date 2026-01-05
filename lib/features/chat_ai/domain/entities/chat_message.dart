class ChatMessage {
  final String id;
  final String text;
  final bool fromUser;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.fromUser,
  });
}
