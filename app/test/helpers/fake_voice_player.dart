import 'dart:async';

import 'package:fairgram/data/voice_player.dart';

/// A [VoicePlayer] that makes no sound. It records what was played, and a
/// test ends playback with [finish] (as if the summary reached its end) or
/// lets the screen stop it.
class FakeVoicePlayer implements VoicePlayer {
  FakeVoicePlayer({this.failPlay = false});

  /// When true, [play] throws, as if the audio couldn't be loaded.
  final bool failPlay;

  final played = <Uri>[];
  int stops = 0;
  Completer<void>? _current;

  bool get isPlaying => _current != null;

  @override
  Future<void> play(Uri url) async {
    await stop();
    if (failPlay) throw Exception('cannot play');
    played.add(url);
    _current = Completer<void>();
  }

  @override
  Future<void> get done => _current?.future ?? Future.value();

  @override
  Future<void> stop() async {
    if (_current != null) stops++;
    _end();
  }

  /// The summary played to its end.
  void finish() => _end();

  void _end() {
    final current = _current;
    _current = null;
    if (current != null && !current.isCompleted) current.complete();
  }

  @override
  Future<void> dispose() async => _end();
}
