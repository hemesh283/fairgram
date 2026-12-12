import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../data/language_choice.dart';
import '../data/providers.dart';
import '../data/voice_player.dart';
import '../l10n/app_localizations.dart';

/// "▶ Listen": plays a spoken summary of one ledger entry in the person's
/// language (task H5). Three looks, always at least 56 px tall:
///
/// - ready: ▶ "Listen"
/// - loading: a spinner, disabled, while read-aloud makes or finds the audio
/// - playing: ■ "Playing · tap to stop"; a tap stops it
///
/// If it fails, a snackbar shows `listenFailedMessage`.
class ListenButton extends ConsumerStatefulWidget {
  const ListenButton({super.key, required this.entryId, this.enabled = true});

  final String entryId;

  /// False while the card is busy (confirming or flagging).
  final bool enabled;

  @override
  ConsumerState<ListenButton> createState() => _ListenButtonState();
}

enum _Phase { ready, loading, playing }

class _ListenButtonState extends ConsumerState<ListenButton> {
  _Phase _phase = _Phase.ready;

  /// Kept so dispose can stop it (ref can't be used in dispose).
  late final VoicePlayer _player = ref.read(voicePlayerProvider);

  @override
  void dispose() {
    // Leaving the screen stops this entry's summary.
    if (_phase == _Phase.playing) _player.stop();
    super.dispose();
  }

  Future<void> _onTap() async {
    final player = _player;
    if (_phase == _Phase.playing) {
      await player.stop(); // ends `done` below, which resets the button
      return;
    }
    if (_phase == _Phase.loading) return;

    final strings = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final errorColor = Theme.of(context).colorScheme.error;
    final language = aiLanguage(ref);

    setState(() => _phase = _Phase.loading);
    try {
      await ref.read(aiRepositoryProvider).readAloud(widget.entryId, language);
      if (!mounted) return;
      setState(() => _phase = _Phase.playing);
      await player.done;
    } catch (_) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(strings.listenFailedMessage),
            backgroundColor: errorColor,
          ),
        );
    } finally {
      if (mounted) setState(() => _phase = _Phase.ready);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final playing = _phase == _Phase.playing;
    final loading = _phase == _Phase.loading;

    return FilledButton.tonalIcon(
      key: ValueKey('listen-${widget.entryId}'),
      onPressed: loading || (!widget.enabled && !playing) ? null : _onTap,
      style: FilledButton.styleFrom(
        minimumSize: const Size(minTouchTarget, minTouchTarget),
        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        iconSize: 28,
      ),
      icon: loading
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            )
          : Icon(playing ? Icons.stop_rounded : Icons.play_arrow),
      label: Text(playing ? strings.listenPlayingButton : strings.listenButton),
    );
  }
}
