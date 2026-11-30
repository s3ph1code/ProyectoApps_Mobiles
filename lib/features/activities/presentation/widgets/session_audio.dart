import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/activity.dart';
import '../bloc/activity_session_state.dart';

/// Control de sonido local. No cambia el temporizador, BLoC ni persistencia.
class SessionAudio extends StatefulWidget {
  final ActivitySessionState state;
  final Activity activity;
  final Widget Function(Widget audioControl) builder;
  const SessionAudio({
    super.key,
    required this.state,
    required this.activity,
    required this.builder,
  });
  @override
  State<SessionAudio> createState() => _SessionAudioState();
}

class _SessionAudioState extends State<SessionAudio>
    with WidgetsBindingObserver {
  AudioPlayer? _ambient;
  AudioPlayer? _cue;
  Future<void> _queue = Future.value();
  bool _enabled = const bool.fromEnvironment(
    'DOULAPP_AUDIO',
    defaultValue: true,
  );
  bool _foreground = true;
  bool _visible = false;
  bool _playing = false;
  bool _started = false;
  bool _ended = false;
  bool _closed = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _foreground = lifecycle == null || lifecycle == AppLifecycleState.resumed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible = ModalRoute.of(context)?.isCurrent ?? true;
    _sync();
  }

  @override
  void didUpdateWidget(covariant SessionAudio oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.runtimeType != widget.state.runtimeType) _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _sync();
  }

  String get _track {
    final title = widget.activity.title.toLowerCase();
    if (title.contains('respir') || title.contains('4-7-8')) {
      return 'breath.wav';
    }
    if (title.contains('estir') || title.contains('movimiento')) {
      return 'movement.wav';
    }
    return 'calm.wav';
  }

  void _sync() {
    _queue = _queue.then((_) async {
      if (_closed || _failed) return;
      try {
        final audible = _enabled && _foreground && _visible;
        final active = widget.state is ActivitySessionActive;
        final completed = widget.state is ActivitySessionCompleted;
        if (!audible || !active) {
          if (_playing) {
            await _ambient?.stop();
            _playing = false;
          }
          if (!audible || !completed) await _cue?.stop();
        }
        if (_closed || !audible) return;
        if (active && !_playing) {
          _ambient ??= AudioPlayer();
          _cue ??= AudioPlayer();
          if (!_started) {
            _started = true;
            await _cue!.play(AssetSource('audio/start.wav'), volume: .22);
          }
          if (!['watch', 'listen'].contains(widget.activity.modality.code)) {
            await _ambient!.setReleaseMode(ReleaseMode.loop);
            await _ambient!.play(AssetSource('audio/$_track'), volume: .12);
          }
          _playing = true;
        }
        if (completed && !_ended && _started) {
          _ended = true;
          await _cue?.stop();
          await _cue?.play(AssetSource('audio/end.wav'), volume: .23);
        }
      } catch (_) {
        _failed = true;
        try {
          await _ambient?.stop();
          await _cue?.stop();
        } catch (_) {}
        if (mounted && !_closed) setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _closed = true;
    WidgetsBinding.instance.removeObserver(this);
    _queue = _queue.then((_) async {
      try {
        await _ambient?.dispose();
      } catch (_) {}
      try {
        await _cue?.dispose();
      } catch (_) {}
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    Material(
      color: const Color(0xAFFFFFFF),
      shape: const CircleBorder(),
      child: IconButton(
        key: const Key('session_audio_toggle'),
        tooltip: _failed
            ? 'Audio no disponible'
            : (_enabled ? 'Silenciar sonido' : 'Activar sonido'),
        onPressed: _failed
            ? null
            : () {
                setState(() => _enabled = !_enabled);
                _sync();
              },
        icon: Icon(
          _enabled && !_failed
              ? Icons.volume_up_outlined
              : Icons.volume_off_outlined,
        ),
      ),
    ),
  );
}
