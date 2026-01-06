import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class GeminiClient {
  static const _apiBase = 'https://generativelanguage.googleapis.com';

  final String _apiKey;

  GeminiClient._(this._apiKey);

  factory GeminiClient() {
    final key = dotenv.env['GEMINI_API_KEY'];
    // Si no está configurada, seguimos creando el cliente con
    // una API key vacía para poder manejar el error en tiempo de ejecución
    // sin romper la creación del Cubit/pantalla.
    return GeminiClient._(key ?? '');
  }

  Future<String> sendMessage(String prompt, {List<String> history = const []}) async {
    if (_apiKey.isEmpty) {
      throw Exception(
        'La IA no está configurada. Falta GEMINI_API_KEY en el archivo .env.',
      );
    }
    // Permite configurar el modelo desde .env, por ejemplo:
    // GEMINI_MODEL=gemini-2.5-flash-lite  (o models/gemini-2.5-flash-lite)
    final rawModel = dotenv.env['GEMINI_MODEL'] ?? 'models/gemini-1.5-flash-latest';
    final modelPath = rawModel.startsWith('models/') ? rawModel : 'models/$rawModel';
    final uri = Uri.parse('$_apiBase/v1/$modelPath:generateContent?key=$_apiKey');

    final contents = <Map<String, dynamic>>[...
      history.map((h) => {
            'parts': [
              {'text': h},
            ],
          }),
      {
        'parts': [
          {'text': prompt},
        ],
      },
    ];

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'contents': contents}),
    );

    if (response.statusCode != 200) {
      throw Exception('Error Gemini: ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = data['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      return 'Sin respuesta';
    }

    final content = candidates.first['content'] as Map<String, dynamic>;
    final parts = content['parts'] as List<dynamic>;
    return parts.map((p) => p['text'] as String? ?? '').join('\n');
  }
}
