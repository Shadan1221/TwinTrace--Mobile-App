import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/audio_service.dart';
import '../services/haptics_service.dart';

final hapticsServiceProvider = Provider<HapticsService>((ref) {
  final service = MethodChannelHapticsService();
  service.init();
  return service;
});

final audioServiceProvider = Provider<AudioService>((ref) {
  final service = AppAudioService();
  service.init();
  ref.onDispose(() => service.dispose());
  return service;
});

class SoundMutedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
  void setMuted(bool muted) => state = muted;
}

final soundMutedProvider =
    NotifierProvider<SoundMutedNotifier, bool>(SoundMutedNotifier.new);

class HapticsEnabledNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;
  void setEnabled(bool enabled) => state = enabled;
}

final hapticsEnabledProvider =
    NotifierProvider<HapticsEnabledNotifier, bool>(HapticsEnabledNotifier.new);

class HapticsIntensityNotifier extends Notifier<HapticIntensity> {
  @override
  HapticIntensity build() => HapticIntensity.medium;

  void setIntensity(HapticIntensity intensity) => state = intensity;
}

final hapticsIntensityProvider =
    NotifierProvider<HapticsIntensityNotifier, HapticIntensity>(
        HapticsIntensityNotifier.new);
