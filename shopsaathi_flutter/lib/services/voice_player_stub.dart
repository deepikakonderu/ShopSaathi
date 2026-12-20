import 'voice_player.dart';

VoicePlayer createVoicePlayer() => _StubVoicePlayer();

class _StubVoicePlayer implements VoicePlayer {
  @override
  void unlock() {}

  @override
  Future<void> playBase64(
    String audioBase64, {
    String mimeType = 'audio/mpeg',
    void Function()? onComplete,
  }) async {
    onComplete?.call();
  }

  @override
  void stop() {}

  @override
  void dispose() {}
}
