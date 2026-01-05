import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class GeminiClient {
  static const _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';

  final String _apiKey;

  GeminiClient._(this._apiKey);

  factory GeminiClient() {
    final key = dotenv.env['GEMINI_API_KEY'];
    if (key == null || key.isEmpty) {
      throw StateError('GEMINI_API_KEY no configurada en .env');
    }
    return GeminiClient._(key);
  }

  Future<String> sendMessage(String prompt, {List<String> history = const []}) async {
    final uri = Uri.parse('$_baseUrl?key=$_apiKey');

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
