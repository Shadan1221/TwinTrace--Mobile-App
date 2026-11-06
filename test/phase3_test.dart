import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twintrace/core/providers/service_providers.dart';
import 'package:twintrace/core/services/audio_service.dart';
import 'package:twintrace/core/services/haptics_service.dart';
import 'package:twintrace/features/game/presentation/game_screen.dart';

class MockHapticsService implements HapticsService {
  final List<HapticPattern> playedPatterns = [];
  bool _isEnabled = true;
  HapticIntensity _intensity = HapticIntensity.medium;

  @override
  bool get isEnabled => _isEnabled;

  @override
  HapticIntensity get intensity => _intensity;

  @override
  Future<void> init() async {}

  @override
  Future<void> play(HapticPattern pattern) async {
    if (_isEnabled) {
      playedPatterns.add(pattern);
    }
  }

  @override
  Future<void> setEnabled(bool enabled) async {
    _isEnabled = enabled;
  }

  @override
  Future<void> setIntensity(HapticIntensity intensity) async {
    _intensity = intensity;
  }
}

class MockAudioService implements AudioService {
  final List<SoundEffect> playedEffects = [];
  bool _isMuted = false;

  @override
  bool get isMuted => _isMuted;

  @override
  Future<void> init() async {}

  @override
  Future<void> play(SoundEffect effect) async {
    if (!_isMuted) {
      playedEffects.add(effect);
    }
  }

  @override
  Future<void> setMuted(bool muted) async {
    _isMuted = muted;
  }

  @override
  void dispose() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 3 Haptics & Audio Tests', () {
    test('Haptic patterns have valid unique identifiers', () {
      final ids = HapticPattern.values.map((p) => p.id).toSet();
      expect(ids.length, HapticPattern.values.length);
      expect(ids.contains('start_dot'), isTrue);
      expect(ids.contains('off_track'), isTrue);
      expect(ids.contains('in_sync_hum'), isTrue);
      expect(ids.contains('celebration'), isTrue);
    });

    test('Sound effects have valid asset paths', () {
      final paths = SoundEffect.values.map((s) => s.assetPath).toSet();
      expect(paths.length, SoundEffect.values.length);
      expect(paths.contains('audio/pop.wav'), isTrue);
      expect(paths.contains('audio/chime.wav'), isTrue);
      expect(paths.contains('audio/star.wav'), isTrue);
      expect(paths.contains('audio/swish.wav'), isTrue);
    });

    test('MethodChannelHapticsService defaults and fallbacks gracefully', () async {
      final service = MethodChannelHapticsService();
      expect(service.isEnabled, isTrue);
      expect(service.intensity, HapticIntensity.medium);

      await service.init();
      // Should not throw even in test environment without native Android channel
      await service.play(HapticPattern.startDot);
      await service.setIntensity(HapticIntensity.high);
      expect(service.intensity, HapticIntensity.high);

      await service.setEnabled(false);
      expect(service.isEnabled, isFalse);
    });

    testWidgets('GameScreen integrates mock haptics and audio services', (tester) async {
      final mockHaptics = MockHapticsService();
      final mockAudio = MockAudioService();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            hapticsServiceProvider.overrideWithValue(mockHaptics),
            audioServiceProvider.overrideWithValue(mockAudio),
          ],
          child: const MaterialApp(
            home: GameScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Quick Erase button triggers swish and erase tick
      final eraseBtn = find.text('Quick Erase');
      expect(eraseBtn, findsOneWidget);
      await tester.tap(eraseBtn);
      await tester.pump();

      expect(mockAudio.playedEffects.contains(SoundEffect.eraseSwish), isTrue);
      expect(mockHaptics.playedPatterns.contains(HapticPattern.eraseTick), isTrue);

      // Tap sound mute toggle
      final soundToggle = find.byTooltip('Mute Sound');
      expect(soundToggle, findsOneWidget);
      await tester.tap(soundToggle);
      await tester.pump();

      expect(mockAudio.isMuted, isTrue);

      // Tap haptic toggle
      final hapticToggle = find.byTooltip('Disable Haptics');
      expect(hapticToggle, findsOneWidget);
      await tester.tap(hapticToggle);
      await tester.pump();

      expect(mockHaptics.isEnabled, isFalse);
    });
  });
}

