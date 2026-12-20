import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

class BillEndpoint extends Endpoint {
  /// Returns a JSON array string of extracted bill items.
  Future<String> extractBillItemsJson(
    Session session,
    ByteData imageBytes, {
    String mimeType = 'image/jpeg',
  }) async {
    final apiKey = session.passwords['geminiApiKey'];
    if (apiKey == null || apiKey.trim().isEmpty) {
      throw Exception('Missing geminiApiKey in config/passwords.yaml');
    }

    final uint8List = imageBytes.buffer.asUint8List(
      imageBytes.offsetInBytes,
      imageBytes.lengthInBytes,
    );
    final base64Image = base64Encode(uint8List);

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent?key=${apiKey.trim()}',
    );

    const prompt = '''
Extract all purchased or billed product line items from this shop bill image.
Return ONLY a valid JSON array (no markdown fences, no extra text).
Each object must contain:
- "name": string (product name)
- "qty": number (quantity purchased)
- "unit": string (e.g., "kg", "liter", "packet", "pcs")
- "price": number (unit price in INR)
- "supplierName": string or null
If no items are clearly readable, return [].
''';

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': prompt},
              {
                'inline_data': {
                  'mime_type': mimeType,
                  'data': base64Image,
                },
              },
            ],
          },
        ],
        'generationConfig': {
          'temperature': 0.1,
          'responseMimeType': 'application/json',
        },
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Gemini Vision API error (${response.statusCode}): ${response.body}',
      );
    }

    final decoded = jsonDecode(response.body);
    final candidates = decoded['candidates'];
    if (candidates is! List || candidates.isEmpty) {
      return '[]';
    }

    final parts = candidates[0]['content']?['parts'];
    final rawText = (parts is List && parts.isNotEmpty)
        ? (parts[0]['text']?.toString() ?? '[]')
        : '[]';

    return rawText
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();
  }
}
