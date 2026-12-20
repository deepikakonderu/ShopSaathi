import 'voice_player_stub.dart'
    if (dart.library.js_interop) 'voice_player_web.dart';

/// Plays synthesized agent voice audio (web-first, Wasm-safe).
abstract class VoicePlayer {
  factory VoicePlayer() => createVoicePlayer();

  /// Call synchronously inside a user tap/submit handler so browsers allow
  /// audio playback after async server requests complete.
  void unlock();

  Future<void> playBase64(
    String audioBase64, {
    String mimeType = 'audio/mpeg',
    void Function()? onComplete,
  });

  void stop();

  void dispose();
}
