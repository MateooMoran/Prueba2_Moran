import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../cubits/chat_ai_cubit.dart';

class ChatAIScreen extends StatefulWidget {
  const ChatAIScreen({super.key});

  @override
  State<ChatAIScreen> createState() => _ChatAIScreenState();
}

class _ChatAIScreenState extends State<ChatAIScreen> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final userId = Supabase.instance.client.auth.currentUser?.id ?? '';
    return BlocProvider(
      create: (_) => ChatAICubit(userId: userId),
      child: Scaffold(
        appBar: AppBar(title: const Text('Asistente IA - PetAdopt')),
        body: Column(
          children: [
            Expanded(
              child: BlocBuilder<ChatAICubit, ChatAIState>(
                builder: (context, state) {
                  if (state.isLoading && state.messages.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return Column(
                    children: [
                      if (state.error != null)
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'No se pudo conectar al asistente IA. Intenta más tarde.',
                                style: TextStyle(color: Colors.red),
                              ),
                              const SizedBox(height: 4),
                              // Detalle técnico para depuración
                              Text(
                                state.error!,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: state.messages.length,
                          itemBuilder: (context, index) {
                            final msg = state.messages[index];
                            final align = msg.fromUser
                                ? Alignment.centerRight
                                : Alignment.centerLeft;
                            final color = msg.fromUser
                                ? Colors.teal.shade200
                                : Colors.grey.shade300;
                            return Align(
                              alignment: align,
                              child: Container(
                                margin:
                                    const EdgeInsets.symmetric(vertical: 4),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: color,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(msg.text),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            Builder(
              builder: (innerContext) {
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          decoration: const InputDecoration(
                            hintText:
                                'Escribe tu pregunta sobre cuidados...',
                          ),
                          onSubmitted: (text) {
                            final t = text.trim();
                            if (t.isEmpty) return;
                            innerContext.read<ChatAICubit>().send(t);
                            _controller.clear();
                          },
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send),
                        onPressed: () {
                          final text = _controller.text.trim();
                          if (text.isEmpty) return;
                          innerContext
                              .read<ChatAICubit>()
                              .send(text);
                          _controller.clear();
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
