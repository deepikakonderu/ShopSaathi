import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'voice_player.dart';

VoicePlayer createVoicePlayer() => _WebVoicePlayer();

class _WebVoicePlayer implements VoicePlayer {
  final web.HTMLAudioElement _audio = web.HTMLAudioElement()..preload = 'auto';
  bool _listenersAttached = false;
  int _playId = 0;
  void Function()? _onComplete;

  void _ensureListeners() {
    if (_listenersAttached) return;
    _listenersAttached = true;

    _audio.addEventListener(
      'ended',
      ((web.Event _) {
        final cb = _onComplete;
        _onComplete = null;
        cb?.call();
      }).toJS,
    );

    _audio.addEventListener(
      'error',
      ((web.Event _) {
        final cb = _onComplete;
        _onComplete = null;
        cb?.call();
      }).toJS,
    );
  }

  @override
  void unlock() {
    _ensureListeners();
    // Prime the reusable audio element inside the user gesture so Chrome/Edge
    // allow playback once the async TTS request returns.
    if (_audio.src.isEmpty) {
      // Tiny silent WAV (44 bytes + 1 sample)
      _audio.src =
          'data:audio/wav;base64,UklGRigAAABXQVZFZm10IBIAAAABAAEARKwAAIhYAQACABAAAABkYXRhAgAAAAEA';
      _audio.muted = true;
      _audio.play().toDart.then((_) {
        _audio.pause();
        _audio.muted = false;
      }).catchError((_) {
        _audio.muted = false;
      });
    }
  }

  @override
  Future<void> playBase64(
    String audioBase64, {
    String mimeType = 'audio/mpeg',
    void Function()? onComplete,
  }) async {
    _ensureListeners();
    final currentPlayId = ++_playId;
    _onComplete = onComplete;

    _audio.pause();
    _audio.muted = false;
    _audio.volume = 1.0;
    _audio.src = 'data:$mimeType;base64,$audioBase64';
    _audio.load();

    try {
      await _audio.play().toDart;
    } catch (_) {
      if (_playId == currentPlayId) {
        _onComplete = null;
      }
      rethrow;
    }
  }

  @override
  void stop() {
    _playId++;
    _onComplete = null;
    _audio.pause();
    _audio.currentTime = 0;
  }

  @override
  void dispose() {
    stop();
    _audio.removeAttribute('src');
  }
}
