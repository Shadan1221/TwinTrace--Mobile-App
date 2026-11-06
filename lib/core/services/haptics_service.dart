import 'package:flutter/services.dart';

enum HapticPattern {
  startDot('start_dot'),
  progressTick('progress_tick'),
  offTrack('off_track'),
  inSyncHum('in_sync_hum'),
  endDot('end_dot'),
  celebration('celebration'),
  eraseTick('erase_tick');

  final String id;
  const HapticPattern(this.id);
}

enum HapticIntensity {
  low('low'),
  medium('medium'),
  high('high');

  final String id;
  const HapticIntensity(this.id);
}

abstract class HapticsService {
  bool get isEnabled;
  HapticIntensity get intensity;

  Future<void> init();
  Future<void> play(HapticPattern pattern);
  Future<void> setEnabled(bool enabled);
  Future<void> setIntensity(HapticIntensity intensity);
}

class MethodChannelHapticsService implements HapticsService {
  static const MethodChannel _channel = MethodChannel('com.twintrace.kids/haptics');

  bool _isEnabled = true;
  HapticIntensity _intensity = HapticIntensity.medium;
  bool _channelAvailable = false;

  @override
  bool get isEnabled => _isEnabled;

  @override
  HapticIntensity get intensity => _intensity;

  @override
  Future<void> init() async {
    try {
      final supported = await _channel.invokeMethod<bool>('isSupported');
      _channelAvailable = supported ?? false;
    } catch (_) {
      _channelAvailable = false;
    }
  }

  @override
  Future<void> setEnabled(bool enabled) async {
    _isEnabled = enabled;
    if (_channelAvailable) {
      try {
        await _channel.invokeMethod('setEnabled', {'enabled': enabled});
      } catch (_) {}
    }
  }

  @override
  Future<void> setIntensity(HapticIntensity intensity) async {
    _intensity = intensity;
    if (_channelAvailable) {
      try {
        await _channel.invokeMethod('setIntensity', {'level': intensity.id});
      } catch (_) {}
    }
  }

  @override
  Future<void> play(HapticPattern pattern) async {
    if (!_isEnabled) return;

    if (_channelAvailable) {
      try {
        await _channel.invokeMethod('playPattern', {'pattern': pattern.id});
        return;
      } catch (_) {
        // Fallback below
      }
    }

    // Platform fallback via Flutter's built-in HapticFeedback
    switch (pattern) {
      case HapticPattern.startDot:
      case HapticPattern.endDot:
        await HapticFeedback.mediumImpact();
      case HapticPattern.progressTick:
      case HapticPattern.eraseTick:
      case HapticPattern.inSyncHum:
        await HapticFeedback.selectionClick();
      case HapticPattern.offTrack:
        await HapticFeedback.heavyImpact();
      case HapticPattern.celebration:
        await HapticFeedback.vibrate();
    }
  }
}

