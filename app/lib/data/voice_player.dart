/// Plays the voice summaries that the read-aloud Edge Function returns.
///
/// Screens never import `audioplayers`: they read `voicePlayerProvider`
/// (to stop playback and to know when it ends), and
/// `SupabaseAiRepository.readAloud` starts playback through it. Tests
/// give a fake player, so no sound is made and no plugin is needed.
library;

import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

abstract class VoicePlayer {
  /// Starts playing [url], stopping anything already playing. Completes
  /// once playback has started.
  Future<void> play(Uri url);

  /// Completes when the current playback has ended: it finished, was
  /// stopped, or failed. Already complete when nothing is playing.
  Future<void> get done;

  /// Stops playback (does nothing if nothing is playing).
  Future<void> stop();

  /// Frees the audio player.
  Future<void> dispose();
}

/// The real player, on Android and web, with the `audioplayers` package.
/// The platform player is made on the first [play], so building screens
/// and tests never touches the plugin.
class AudioplayersVoicePlayer implements VoicePlayer {
  AudioPlayer? _player;
  StreamSubscription<void>? _completeSub;
  Completer<void>? _current;

  @override
  Future<void> get done => _current?.future ?? Future.value();

  @override
  Future<void> play(Uri url) async {
    await stop();
    final player = _player ??= AudioPlayer();
    _completeSub ??= player.onPlayerComplete.listen((_) => _end());
    _current = Completer<void>();
    try {
      await player.play(UrlSource(url.toString()));
    } catch (_) {
      _end();
      rethrow;
    }
  }

  @override
  Future<void> stop() async {
    _end();
    await _player?.stop();
  }

  void _end() {
    final current = _current;
    _current = null;
    if (current != null && !current.isCompleted) current.complete();
  }

  @override
  Future<void> dispose() async {
    _end();
    await _completeSub?.cancel();
    await _player?.dispose();
    _player = null;
  }
}
