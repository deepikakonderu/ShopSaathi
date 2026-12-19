import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class GnaniVoiceService {
  static const String apiKey = String.fromEnvironment(
    'GNANI_API_KEY',
    defaultValue: 'YOUR_GNANI_API_KEY',
  );
  static const String baseUrl = 'https://api.vachana.ai';

  /// Web- & Mobile-safe audio transcription (uses bytes instead of dart:io File)
  static Future<String> transcribeAudioBytes({
    required Uint8List audioBytes,
    String filename = 'audio.wav',
    String languageCode = 'indic-auto',
  }) async {
    final uri = Uri.parse('$baseUrl/stt/v3');
    final request = http.MultipartRequest('POST', uri)
      ..headers['X-API-Key-ID'] = apiKey
      ..fields['model'] = 'prisma-v3.0'
      ..fields['language_code'] = languageCode
      ..files.add(
        http.MultipartFile.fromBytes(
          'audio_file',
          audioBytes,
          filename: filename,
        ),
      );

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
    throw Exception('Gnani TTS error (${response.statusCode}): ${response.body}');
  }
}

class N8nWebhookService {
  // Exact Make.com webhook URL (do NOT append /$eventType)
  static const String baseWebhook =
      'https://hook.eu1.make.com/w3krjindh72x34mkisuy2fttzs0uox2q';

  /// Note: On Flutter Web, browsers block direct Make.com calls due to CORS.
  /// Always trigger payment reminders via Serverpod: client.shop.sendDueReminder(id).
  static Future<void> sendEvent(
    String eventType,
    Map<String, dynamic> payload,
  ) async {
    if (kIsWeb) {
      debugPrint(
        'Skipped direct browser webhook for "$eventType" to avoid CORS. '
        'Route through Serverpod instead.',
      );
      return;
    }

    try {
      await http
          .post(
            Uri.parse(baseWebhook),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'eventType': eventType,
              ...payload,
            }),
          )
          .timeout(const Duration(seconds: 6));
    } catch (e) {
      debugPrint('Webhook error for "$eventType": $e');
    }
  }
}