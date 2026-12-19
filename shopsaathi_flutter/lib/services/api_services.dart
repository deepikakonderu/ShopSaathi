import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class GnaniVoiceService {
  static const String apiKey = String.fromEnvironment('GNANI_API_KEY', defaultValue: 'YOUR_GNANI_API_KEY');
  static const String baseUrl = 'https://api.vachana.ai';

  static Future<String> transcribeAudio({
    required File audioFile,
    String languageCode = 'indic-auto',
  }) async {
    final uri = Uri.parse('$baseUrl/stt/v3');
    final request = http.MultipartRequest('POST', uri)
      ..headers['X-API-Key-ID'] = apiKey
      ..fields['model'] = 'prisma-v3.0'
      ..fields['language_code'] = languageCode
      ..files.add(await http.MultipartFile.fromPath('audio_file', audioFile.path));

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return data['transcript']?.toString() ?? '';
    }
    throw Exception('Gnani STT error (${response.statusCode}): ${response.body}');
  }

  static Future<List<int>> synthesizeSpeech({
    required String text,
    String languageCode = 'hi-IN',
    String voice = 'Shivani',
  }) async {
    final uri = Uri.parse('$baseUrl/tts');
    final response = await http.post(
      uri,
      headers: {
        'X-API-Key-ID': apiKey,
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'text': text,
        'voice': voice,
        'model': 'timbre-v3.0',
        'language': languageCode == 'indic-auto' ? 'hi-IN' : languageCode,
        'audio_config': {
          'sample_rate': 48000,
          'encoding': 'linear_pcm',
          'container': 'wav',
        },
      }),
    );

    if (response.statusCode == 200) {
      return response.bodyBytes;
    }
    throw Exception('Gnani TTS error (${response.statusCode})');
  }
}

class N8nWebhookService {
  static const String baseWebhook = 'https://your-n8n-instance.com/webhook/shopsaathi';

  static Future<void> sendEvent(String eventType, Map<String, dynamic> payload) async {
    try {
      await http
          .post(
            Uri.parse('$baseWebhook/$eventType'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 6));
    } catch (_) {
      // Handled gracefully for demo / offline queue
    }
  }
}
