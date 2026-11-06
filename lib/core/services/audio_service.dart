import 'dart:io';
import 'package:audioplayers/audioplayers.dart';

enum SoundEffect {
  startDotPop('audio/pop.wav'),
  completionChime('audio/chime.wav'),
  starReveal('audio/star.wav'),
  eraseSwish('audio/swish.wav');

  final String assetPath;
  const SoundEffect(this.assetPath);
}

abstract class AudioService {
  bool get isMuted;
  Future<void> init();
  Future<void> play(SoundEffect effect);
  Future<void> setMuted(bool muted);
  void dispose();
}

class AppAudioService implements AudioService {
  bool _isMuted = false;
  final Map<SoundEffect, AudioPlayer> _players = {};
  bool _isTest = false;

  AppAudioService() {
    try {
      _isTest = Platform.environment.containsKey('FLUTTER_TEST');
    } catch (_) {
      _isTest = true;
    }
  }

  @override
  bool get isMuted => _isMuted;

  @override
  Future<void> init() async {
    if (_isTest) return;

    try {
      for (final effect in SoundEffect.values) {
        final player = AudioPlayer();
        await player
            .setPlayerMode(PlayerMode.lowLatency)
            .timeout(const Duration(milliseconds: 250));
        await player
            .setSource(AssetSource(effect.assetPath))
            .timeout(const Duration(milliseconds: 250));
        _players[effect] = player;
      }
    } catch (_) {
      // In tests or unsupported environments, audio fails gracefully
    }
  }

  @override
  Future<void> setMuted(bool muted) async {
    _isMuted = muted;
  }

  @override
  Future<void> play(SoundEffect effect) async {
    if (_isMuted || _isTest) return;

    try {
      final player = _players[effect];
      if (player != null) {
        await player.stop().timeout(const Duration(milliseconds: 150));
        await player
            .play(AssetSource(effect.assetPath))
            .timeout(const Duration(milliseconds: 150));
      } else {
        final tempPlayer = AudioPlayer();
        await tempPlayer
            .setPlayerMode(PlayerMode.lowLatency)
            .timeout(const Duration(milliseconds: 150));
        await tempPlayer
            .play(AssetSource(effect.assetPath))
            .timeout(const Duration(milliseconds: 150));
      }
    } catch (_) {
      // Audio playback errors are non-fatal
    }
  }

  @override
  void dispose() {
    for (final player in _players.values) {
      player.dispose();
    }
    _players.clear();
  }
}
