import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../cores/config/api_keys.dart';
import '../domain/chatbot_repository.dart';

class GeminiChatbotRepository implements ChatbotRepository {
  GeminiChatbotRepository({
    http.Client? client,
    String? apiKey,
    this.model = 'gemini-3.8-flash',
  })  : _client = client ?? http.Client(),
        _apiKey = apiKey ?? ApiKeys.chatbot;

  final http.Client _client;
  final String _apiKey;
  final String model;

  String _buildPrompt(String userText) {
    return 'kamu adalah pengguna aplikasi home assistant sebagai chatbot assistant berikut promptnya : $userText:';
  }

  @override
  Future<String> reply(String message) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Pesan tidak boleh kosong.');
    }

    if (_apiKey.trim().isEmpty) {
      throw StateError(
        'CHATBOT_API_KEY belum diatur. Jalankan dengan --dart-define=CHATBOT_API_KEY=...',
      );
    }

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$_apiKey',
    );

    http.Response? response;
    for (var attempt = 0; attempt < 3; attempt++) {
      response = await _client.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': _buildPrompt(trimmed)},
              ],
            },
          ],
        }),
      );

      if (response.statusCode != 503 || attempt == 2) {
        break;
      }

      await Future<void>.delayed(Duration(milliseconds: 500 * (attempt + 1)));
    }

    if (response == null) {
      throw Exception('Tidak ada respons dari Gemini.');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Gagal menghubungi Gemini (${response.statusCode}): ${response.body}',
      );
    }

    final Map<String, dynamic> data =
        jsonDecode(response.body) as Map<String, dynamic>;

    final candidates = data['candidates'] as List<dynamic>?;
    final firstCandidate =
        candidates != null && candidates.isNotEmpty
            ? candidates.first as Map<String, dynamic>
            : null;
    final content = firstCandidate?['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>?;
    final replyText =
        parts != null && parts.isNotEmpty
            ? (parts.first as Map<String, dynamic>)['text'] as String?
            : null;

    if (replyText == null || replyText.trim().isEmpty) {
      throw Exception('Gemini tidak mengembalikan teks balasan.');
    }

    return replyText.trim();
  }
}