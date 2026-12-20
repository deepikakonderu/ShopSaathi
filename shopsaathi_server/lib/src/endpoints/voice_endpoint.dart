import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:serverpod/serverpod.dart';

class VoiceEndpoint extends Endpoint {
  /// Sends recorded audio bytes to Gnani STT v3 and returns transcript + detected language.
  Future<Map<String, String>> transcribeAudio(
    Session session,
    ByteData audioBytes, {
    String languageCode = 'indic-auto',
  }) async {
    final apiKey = session.passwords['gnaniApiKey']?.trim();
    if (apiKey == null || apiKey.isEmpty || apiKey == 'YOUR_GNANI_API_KEY') {
      return {
        'error':
            'Missing valid gnaniApiKey in shopsaathi_server/config/passwords.yaml. '
            'Replace YOUR_GNANI_API_KEY with your Gnani API key and restart the server.',
      };
    }

    final rawBytes = audioBytes.buffer.asUint8List(
      audioBytes.offsetInBytes,
      audioBytes.lengthInBytes,
    );

    final wavBytes = _normalizeWav(rawBytes);

    final uri = Uri.parse('https://api.vachana.ai/stt/v3');
    final request = http.MultipartRequest('POST', uri)
      ..headers['X-API-Key-ID'] = apiKey
      ..fields['model'] = 'prisma-v3.0'
      ..fields['language_code'] = languageCode
      ..files.add(
        http.MultipartFile.fromBytes(
          'audio_file',
          wavBytes,
          filename: 'recording.wav',
          contentType: MediaType('audio', 'wav'),
        ),
      );

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode == 401) {
      return {
        'error':
            'Gnani API key rejected (401 Unauthorized). '
            'Check gnaniApiKey in shopsaathi_server/config/passwords.yaml and restart the server.',
      };
    }

    if (response.statusCode != 200) {
      return {
        'error': 'Gnani API error (${response.statusCode}): ${response.body}',
      };
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return {
      'transcript': data['transcript']?.toString() ?? '',
      'detectedLanguage':
          data['detected_language_code']?.toString() ?? languageCode,
    };
  }

  static const Set<String> _supportedTtsLanguages = {
    'en-IN',
    'hi-IN',
    'te-IN',
    'ta-IN',
    'kn-IN',
    'ml-IN',
    'mr-IN',
    'bn-IN',
    'gu-IN',
    'pa-IN',
  };

  /// Synthesizes text to speech via Gnani TTS (timbre-v3.0) in the selected
  /// language voice and returns base64 MP3 audio bytes (or an `error` message).
  Future<Map<String, String>> synthesizeSpeech(
    Session session,
    String text, {
    String languageCode = 'en-IN',
    String voice = 'Shivani',
  }) async {
    final apiKey = session.passwords['gnaniApiKey']?.trim();
    if (apiKey == null || apiKey.isEmpty || apiKey == 'YOUR_GNANI_API_KEY') {
      return {
        'error':
            'Missing valid gnaniApiKey in shopsaathi_server/config/passwords.yaml.',
      };
    }

    final cleanText = _prepareTextForSpeech(text);
    if (cleanText.isEmpty) {
      return {'error': 'No text to synthesize.'};
    }

    final normalizedLang = _supportedTtsLanguages.contains(languageCode)
        ? languageCode
        : 'hi-IN';

    try {
      final uri = Uri.parse('https://api.vachana.ai/api/v1/tts/inference');
      final response = await http
          .post(
            uri,
            headers: {
              'X-API-Key-ID': apiKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'text': cleanText,
              'voice': voice,
              'model': 'timbre-v3.0',
              'language': normalizedLang,
              'audio_config': {
                'container': 'mp3',
                'sample_rate': 24000,
                'bitrate': '128k',
              },
            }),
          )
          .timeout(const Duration(seconds: 25));

      if (response.statusCode == 401) {
        return {
          'error':
              'Gnani API key rejected (401 Unauthorized) for text-to-speech.',
        };
      }

      if (response.statusCode != 200) {
        return {
          'error': 'Gnani TTS error (${response.statusCode}): ${response.body}',
        };
      }

      final bytes = response.bodyBytes;
      if (bytes.isEmpty) {
        return {'error': 'Gnani TTS returned empty audio.'};
      }

      return {
        'audioBase64': base64Encode(bytes),
        'mimeType': 'audio/mpeg',
        'language': normalizedLang,
      };
    } catch (e) {
      return {'error': 'Gnani TTS request failed: $e'};
    }
  }

  String _prepareTextForSpeech(String raw) {
    var cleaned = raw
        .replaceAll('•', ', ')
        .replaceAll('→', ' to ')
        .replaceAll(RegExp(r'\r?\n+'), '. ')
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .replaceAll(RegExp(r'([.,])\s*([.,])+'), r'$1 ')
        .trim();
    if (cleaned.length > 2000) {
      cleaned = cleaned.substring(0, 2000);
    }
    return cleaned;
  }

  /// Parses a RIFF/WAVE recording, aligns the PCM `data` payload to a whole
  /// number of frames (`blockAlign`), converts 32-bit IEEE float PCM to 16-bit
  /// signed PCM if needed, and rebuilds a canonical 44-byte RIFF/WAVE header.
  Uint8List _normalizeWav(Uint8List rawBytes) {
    if (rawBytes.length < 44) {
      throw FormatException(
        'Recorded WAV audio is too short (${rawBytes.length} bytes).',
      );
    }

    final riff = _readAscii(rawBytes, 0, 4);
    final wave = _readAscii(rawBytes, 8, 4);
    if (riff != 'RIFF' || wave != 'WAVE') {
      final isWebm =
          rawBytes[0] == 0x1A &&
          rawBytes[1] == 0x45 &&
          rawBytes[2] == 0xDF &&
          rawBytes[3] == 0xA3;
      if (isWebm) {
        throw const FormatException(
          'Received WebM/Opus audio instead of WAV. '
          'Please hard-refresh the browser and try recording again.',
        );
      }
      final sig = rawBytes
          .sublist(0, 4)
          .map((b) => b.toRadixString(16).padLeft(2, '0'))
          .join(' ');
      throw FormatException(
        'Expected RIFF/WAVE audio, but got header bytes: $sig',
      );
    }

    final view = ByteData.sublistView(rawBytes);
    int? audioFormat;
    int? numChannels;
    int? sampleRate;
    int? blockAlign;
    int? bitsPerSample;
    int? subFormatCode;
    int? dataOffset;
    int? dataSize;

    var offset = 12;
    while (offset + 8 <= rawBytes.length) {
      final chunkId = _readAscii(rawBytes, offset, 4);
      final chunkSize = view.getUint32(offset + 4, Endian.little);
      final payloadStart = offset + 8;

      if (chunkId == 'fmt ') {
        if (chunkSize < 16 || payloadStart + 16 > rawBytes.length) {
          throw const FormatException('Invalid WAV fmt chunk.');
        }
        audioFormat = view.getUint16(payloadStart, Endian.little);
        numChannels = view.getUint16(payloadStart + 2, Endian.little);
        sampleRate = view.getUint32(payloadStart + 4, Endian.little);
        blockAlign = view.getUint16(payloadStart + 12, Endian.little);
        bitsPerSample = view.getUint16(payloadStart + 14, Endian.little);

        if (audioFormat == 0xFFFE &&
            chunkSize >= 40 &&
            payloadStart + 40 <= rawBytes.length) {
          subFormatCode = view.getUint16(payloadStart + 24, Endian.little);
        }
      } else if (chunkId == 'data') {
        dataOffset = payloadStart;
        final remaining = rawBytes.length - payloadStart;
        if (chunkSize == 0 ||
            chunkSize == 0xFFFFFFFF ||
            chunkSize > remaining) {
          dataSize = remaining;
        } else {
          dataSize = chunkSize;
        }

        if (audioFormat != null || chunkSize == 0 || chunkSize == 0xFFFFFFFF) {
          break;
        }
      }

      if (chunkSize == 0xFFFFFFFF) break;
      final paddedSize = chunkSize.isOdd ? chunkSize + 1 : chunkSize;
      if (paddedSize > rawBytes.length - payloadStart) break;
      offset = payloadStart + paddedSize;
    }

    if (audioFormat == null ||
        numChannels == null ||
        sampleRate == null ||
        blockAlign == null ||
        bitsPerSample == null ||
        dataOffset == null ||
        dataSize == null) {
      throw const FormatException('Missing fmt or data chunk in WAV audio.');
    }

    final effectiveFormat = (audioFormat == 0xFFFE && subFormatCode != null)
        ? subFormatCode
        : audioFormat;

    if (numChannels < 1 ||
        sampleRate <= 0 ||
        bitsPerSample < 8 ||
        bitsPerSample % 8 != 0) {
      throw FormatException(
        'Invalid WAV parameters: channels=$numChannels, '
        'sampleRate=$sampleRate, bitsPerSample=$bitsPerSample.',
      );
    }

    final bytesPerSample = bitsPerSample ~/ 8;
    final expectedBlockAlign = numChannels * bytesPerSample;
    final frameSize = expectedBlockAlign > 0 ? expectedBlockAlign : blockAlign;
    if (frameSize <= 0) {
      throw const FormatException('Invalid WAV blockAlign.');
    }

    final alignedDataLength = dataSize - (dataSize % frameSize);
    if (alignedDataLength <= 0) {
      throw const FormatException(
        'Recorded WAV audio contains no complete frames.',
      );
    }

    var pcmBytes = rawBytes.sublist(dataOffset, dataOffset + alignedDataLength);
    var outAudioFormat = effectiveFormat;
    var outBitsPerSample = bitsPerSample;
    var outBlockAlign = frameSize;

    // Convert 32-bit IEEE float PCM to signed 16-bit PCM for broad STT compatibility.
    if (effectiveFormat == 3 && bitsPerSample == 32) {
      final sampleCount = alignedDataLength ~/ 4;
      final src = ByteData.sublistView(pcmBytes);
      final converted = Uint8List(sampleCount * 2);
      final dst = ByteData.sublistView(converted);
      for (var i = 0; i < sampleCount; i++) {
        final rawSample = src.getFloat32(i * 4, Endian.little);
        final clamped = rawSample.isFinite ? rawSample.clamp(-1.0, 1.0) : 0.0;
        dst.setInt16(i * 2, (clamped * 32767.0).round(), Endian.little);
      }
      pcmBytes = converted;
      outAudioFormat = 1;
      outBitsPerSample = 16;
      outBlockAlign = numChannels * 2;
    }

    final finalDataLength = pcmBytes.length;
    final padByte = finalDataLength.isOdd ? 1 : 0;
    final header = ByteData(44);

    // 'RIFF'
    header.setUint8(0, 0x52);
    header.setUint8(1, 0x49);
    header.setUint8(2, 0x46);
    header.setUint8(3, 0x46);
    header.setUint32(4, 36 + finalDataLength + padByte, Endian.little);

    // 'WAVE'
    header.setUint8(8, 0x57);
    header.setUint8(9, 0x41);
    header.setUint8(10, 0x56);
    header.setUint8(11, 0x45);

    // 'fmt '
    header.setUint8(12, 0x66);
    header.setUint8(13, 0x6D);
    header.setUint8(14, 0x74);
    header.setUint8(15, 0x20);
    header.setUint32(16, 16, Endian.little);
    header.setUint16(20, outAudioFormat, Endian.little);
    header.setUint16(22, numChannels, Endian.little);
    header.setUint32(24, sampleRate, Endian.little);
    header.setUint32(28, sampleRate * outBlockAlign, Endian.little);
    header.setUint16(32, outBlockAlign, Endian.little);
    header.setUint16(34, outBitsPerSample, Endian.little);

    // 'data'
    header.setUint8(36, 0x64);
    header.setUint8(37, 0x61);
    header.setUint8(38, 0x74);
    header.setUint8(39, 0x61);
    header.setUint32(40, finalDataLength, Endian.little);

    final result = Uint8List(44 + finalDataLength + padByte);
    result.setRange(0, 44, header.buffer.asUint8List());
    result.setRange(44, 44 + finalDataLength, pcmBytes);
    return result;
  }

  String _readAscii(Uint8List bytes, int offset, int length) {
    return String.fromCharCodes(bytes.sublist(offset, offset + length));
  }
}
