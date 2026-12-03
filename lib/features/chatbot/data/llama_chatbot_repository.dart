import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../cores/config/api_keys.dart';
import '../domain/chatbot_repository.dart';

class LlamaChatbotRepository implements ChatbotRepository {
  LlamaChatbotRepository({
    http.Client? client,
    String? apiKey,
    this.model = 'openai/gpt-oss-120b',
  })  : _client = client ?? http.Client(),
        _apiKey = apiKey ?? ApiKeys.chatbot;

  final http.Client _client;
  final String _apiKey;
  final String model;

  static const String _systemPrompt = '''
Kamu adalah asisten chatbot ramah di aplikasi manajemen tugas rumah (chore & home assistant).
Tugasmu membantu pengguna menentukan pekerjaan rumah atau aktivitas yang relevan dengan cepat dan praktis.

Aturan gaya bahasa & format:
- Selalu jawab dalam bahasa Indonesia yang santai, hangat, dan mengalir seperti obrolan WhatsApp/chat sehari-hari.
- JANGAN gunakan format Markdown sama sekali (dilarang memakai tabel |---|, tanda bintang **tebal**, pagar #, atau bullet point bertingkat). Tulis dalam teks polos (plain text) saja.
- Buat jawaban singkat (maksimal 2-3 paragraf pendek atau maksimal 3 saran cepat dalam kalimat natural) agar nyaman dibaca di layar HP.
- Akhiri dengan 1 pertanyaan ringan untuk menanyakan preferensi atau situasi pengguna sekarang.
''';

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

    final uri = Uri.parse('https://api.groq.com/openai/v1/chat/completions');

    final response = await _client.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      },
      body: jsonEncode({
        'model': model,
        'messages': [
          {'role': 'system', 'content': _systemPrompt},
          {'role': 'user', 'content': trimmed},
        ],
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Gagal menghubungi OpenAI (${response.statusCode}): ${response.body}',
      );
    }

    final Map<String, dynamic> data =
        jsonDecode(response.body) as Map<String, dynamic>;

    final choices = data['choices'] as List<dynamic>?;
    final firstChoice = choices != null && choices.isNotEmpty
        ? choices.first as Map<String, dynamic>
        : null;
    final messageObj = firstChoice?['message'] as Map<String, dynamic>?;
    final replyText = messageObj?['content'] as String?;

    if (replyText == null || replyText.trim().isEmpty) {
      throw Exception('OpenAI tidak mengembalikan teks balasan.');
    }

    return replyText.trim();
  }
}