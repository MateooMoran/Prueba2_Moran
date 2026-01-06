import 'package:prueba2_petadopt/core/services/gemini_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/chat_message.dart';

class ChatAIRemoteDataSource {
  final GeminiClient client;
  final SupabaseClient supabase;

  ChatAIRemoteDataSource(this.client, this.supabase);

  Future<List<ChatMessage>> loadHistory(String userId) async {
    final response = await supabase
        .from('chat_messages')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: true);

    return (response as List<dynamic>)
        .map((e) => ChatMessage(
              id: e['id'] as String,
              text: e['content'] as String,
              fromUser: e['role'] == 'user',
            ))
        .toList();
  }

  Future<void> saveMessage(String userId, ChatMessage message) async {
    await supabase.from('chat_messages').insert({
      'user_id': userId,
      'role': message.fromUser ? 'user' : 'assistant',
      'content': message.text,
    });
  }

  Future<ChatMessage> sendMessage(String text, List<ChatMessage> history) async {
    final historyTexts = history.map((m) => m.text).toList();
    // Prompt especializado para PetAdopt: asistente de salud y cuidados
    final domainPrompt = '''Eres un asistente virtual de PetAdopt especializado en adopción
y bienestar de mascotas. Respondes siempre en español claro y amigable.

- Da consejos generales sobre salud, bienestar y cuidados de perros y gatos.
- Puedes sugerir buenas prácticas de adopción responsable.
- No eres un veterinario: si detectas síntomas graves o urgentes,
  indica siempre que debe acudir a un profesional.

Pregunta del usuario: $text
''';

    final reply = await client.sendMessage(domainPrompt, history: historyTexts);
    return ChatMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      text: reply,
      fromUser: false,
    );
  }
}
