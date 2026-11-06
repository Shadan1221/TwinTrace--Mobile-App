import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../core/engine/level_model.dart';
import '../../../core/engine/scoring_engine.dart';
import '../../../core/engine/trace_tracker.dart';
import '../../../core/providers/service_providers.dart';
import '../../../core/providers/storage_provider.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/services/haptics_service.dart';
import '../../../core/storage/game_storage.dart';
import '../../levels/data/level_definitions.dart';
import '../domain/touch_zone.dart';
import 'dual_canvas_widget.dart';
import 'painters/ink_notifier.dart';
import 'result_screen.dart';
import 'widgets/tutorial_overlay.dart';

class GameScreen extends ConsumerStatefulWidget {
  final int? initialLevelId;
  final bool showTutorial;

  const GameScreen({super.key, this.initialLevelId, this.showTutorial = false});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  final GlobalKey<DualCanvasWidgetState> _canvasKey = GlobalKey<DualCanvasWidgetState>();
  late final InkNotifier _inkNotifier;
  late final List<LevelData> _levels;
  int _currentLevelIndex = 0;
  int _round = 1;

  late final ScoringEngine _scoringEngine;
  TraceTracker? _leftTracker;
  TraceTracker? _rightTracker;
  double _leftProgress = 0.0;
  double _rightProgress = 0.0;
  bool _roundCompleted = false;
  bool _isErasing = false;
  bool _showingTutorial = false;
  RoundScore? _lastScore;

  LevelData get _currentLevel => _levels[_currentLevelIndex];

  @override
  void initState() {
    super.initState();
    _inkNotifier = InkNotifier();
    _levels = LevelDefinitions.getInitialLevels();
    _scoringEngine = ScoringEngine();
    _showingTutorial = widget.showTutorial;

    if (widget.initialLevelId != null) {
      final found = _levels.indexWhere((lvl) => lvl.id == widget.initialLevelId);
      if (found != -1) {
        _currentLevelIndex = found;
      }
    }
  }

  @override
  void dispose() {
    _inkNotifier.dispose();
    super.dispose();
  }

  void _handleTrackersUpdated(TraceTracker? left, TraceTracker? right) {
    _leftTracker = left;
    _rightTracker = right;
  }

  void _handleProgress(TouchZone zone, double progress, bool onTrack, bool isCompleted) {
    if (zone.isLeft) {
      _leftProgress = progress;
    } else {
      _rightProgress = progress;
    }

    if (_inkNotifier.isLeftActive && _inkNotifier.isRightActive) {
      _scoringEngine.recordSyncSample(_leftProgress, _rightProgress);
    }
  }

  void _handleBothCompleted() {
    if (_roundCompleted) return;
    setState(() {
      _roundCompleted = true;
      _isErasing = true;
      _lastScore = _scoringEngine.evaluate(
        leftAccuracy: _leftTracker?.accuracy ?? 1.0,
        rightAccuracy: _rightTracker?.accuracy ?? 1.0,
      );
    });

    _inkNotifier.startEraseMode();
    ref.read(audioServiceProvider).play(SoundEffect.completionChime);
    ref.read(hapticsServiceProvider).play(HapticPattern.celebration);
  }

  void _handleEraseCompleted() {
    if (!_isErasing) return;
    _isErasing = false;
    _inkNotifier.endEraseMode();

    final score = _lastScore;
    if (score != null) {
      try {
        ref.read(storageProvider).saveLevelProgress(
              LevelProgress(
                levelId: _currentLevel.id,
                stars: score.stars,
                accuracyPercentage: score.accuracyPercentage,
                syncPercentage: score.syncPercentage,
              ),
            );
      } catch (_) {}
    }

    if (_round < _currentLevel.rounds) {
      _showRoundTransitionBanner();
    } else {
      _navigateToResult();
    }
  }

  void _showRoundTransitionBanner() {
    ref.read(audioServiceProvider).play(SoundEffect.starReveal);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        duration: const Duration(milliseconds: 1400),
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(30),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🦉 ', style: TextStyle(fontSize: 24)),
              Text(
                'Round $_round Cleaned! Ready for Round ${_round + 1}!',
                style: const TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    _nextRound();
  }

  void _navigateToResult() {
    final score = _lastScore ??
        const RoundScore(accuracy: 1.0, syncScore: 1.0, stars: 3);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultScreen(level: _currentLevel, score: score),
      ),
    );
  }

  void _restartRound() {
    setState(() {
      _roundCompleted = false;
      _isErasing = false;
      _leftProgress = 0.0;
      _rightProgress = 0.0;
      _scoringEngine.reset();
    });
    _canvasKey.currentState?.resetTrackers();
  }

  void _nextRound() {
    setState(() {
      _round++;
      _roundCompleted = false;
      _isErasing = false;
      _leftProgress = 0.0;
      _rightProgress = 0.0;
      _scoringEngine.reset();
    });
    _canvasKey.currentState?.resetTrackers();
  }

  void _nextLevel() {
    setState(() {
      _currentLevelIndex = (_currentLevelIndex + 1) % _levels.length;
      _round = 1;
      _roundCompleted = false;
      _isErasing = false;
      _leftProgress = 0.0;
      _rightProgress = 0.0;
      _scoringEngine.reset();
    });
    _canvasKey.currentState?.resetTrackers();
  }

  void _previousLevel() {
    setState(() {
      _currentLevelIndex = (_currentLevelIndex - 1 + _levels.length) % _levels.length;
      _round = 1;
      _roundCompleted = false;
      _isErasing = false;
      _leftProgress = 0.0;
      _rightProgress = 0.0;
      _scoringEngine.reset();
    });
    _canvasKey.currentState?.resetTrackers();
  }

  void _handleQuickErase() {
    ref.read(audioServiceProvider).play(SoundEffect.eraseSwish);
    ref.read(hapticsServiceProvider).play(HapticPattern.eraseTick);

    if (_isErasing) {
      _handleEraseCompleted();
    } else {
      _restartRound();
    }
  }

  void _showPauseDialog() {
    final soundMuted = ref.watch(soundMutedProvider);
    final hapticsEnabled = ref.watch(hapticsEnabledProvider);
    final hapticsIntensity = ref.watch(hapticsIntensityProvider);

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: const Row(
                children: [
                  Icon(Icons.pause_circle_filled, color: AppColors.accentGold, size: 28),
                  SizedBox(width: 8),
                  Text(
                    'Paused',
                    style: TextStyle(fontFamily: 'Fredoka', fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SwitchListTile(
                    title: const Text('Sound Effects', style: TextStyle(fontFamily: 'Fredoka')),
                    value: !soundMuted,
                    onChanged: (val) {
                      ref.read(soundMutedProvider.notifier).setMuted(!val);
                      ref.read(audioServiceProvider).setMuted(!val);
                      setDialogState(() {});
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Haptics (Vibration)', style: TextStyle(fontFamily: 'Fredoka')),
                    value: hapticsEnabled,
                    onChanged: (val) {
                      ref.read(hapticsEnabledProvider.notifier).setEnabled(val);
                      ref.read(hapticsServiceProvider).setEnabled(val);
                      setDialogState(() {});
                    },
                  ),
                  if (hapticsEnabled) ...[
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Intensity', style: TextStyle(fontFamily: 'Fredoka', fontSize: 14)),
                        DropdownButton<HapticIntensity>(
                          value: hapticsIntensity,
                          items: HapticIntensity.values.map((intensity) {
                            return DropdownMenuItem(
                              value: intensity,
                              child: Text(intensity.id.toUpperCase(),
                                  style: const TextStyle(fontFamily: 'Fredoka', fontSize: 13)),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              ref.read(hapticsIntensityProvider.notifier).setIntensity(val);
                              ref.read(hapticsServiceProvider).setIntensity(val);
                              ref.read(hapticsServiceProvider).play(HapticPattern.progressTick);
                              setDialogState(() {});
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Resume', style: TextStyle(fontFamily: 'Fredoka', fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final hapticsService = ref.watch(hapticsServiceProvider);
    final audioService = ref.watch(audioServiceProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // Top HUD Banner
                _buildTopBanner(),

                // Erase Mode Scrub Prompt Banner
                if (_isErasing)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 2.0),
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                    decoration: BoxDecoration(
                      color: AppColors.accentGold.withAlpha(220),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(15),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('🧽 ', style: TextStyle(fontSize: 18)),
                        Text(
                          'Path Complete! Scrub the board clean with both hands!',
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                // Split Drawing Board with Level and Trackers
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                    child: DualCanvasWidget(
                      key: _canvasKey,
                      inkNotifier: _inkNotifier,
                      level: _currentLevel,
                      hapticsService: hapticsService,
                      audioService: audioService,
                      onTrackersUpdated: _handleTrackersUpdated,
                      onProgress: _handleProgress,
                      onBothCompleted: _handleBothCompleted,
                      onEraseCompleted: _handleEraseCompleted,
                    ),
                  ),
                ),

                // Bottom Control Bar
                _buildBottomBar(),
              ],
            ),

            // Tutorial Overlay
            if (_showingTutorial)
              TutorialOverlay(
                onDismiss: () {
                  setState(() => _showingTutorial = false);
                  try {
                    ref.read(storageProvider).setTutorialSeen(true);
                  } catch (_) {}
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBanner() {
    final soundMuted = ref.watch(soundMutedProvider);
    final hapticsEnabled = ref.watch(hapticsEnabledProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Level Title & Selector
          Flexible(
            flex: 3,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColors.textDark),
                  onPressed: _previousLevel,
                  tooltip: 'Previous Level',
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(10),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            'Level ${_currentLevel.id}: ${_currentLevel.title}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        ...List.generate(3, (idx) {
                          final hasStar = idx < _currentLevel.stars;
                          return Icon(
                            hasStar ? Icons.star_rounded : Icons.star_outline_rounded,
                            color: hasStar ? AppColors.accentGold : AppColors.textMuted,
                            size: 16,
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: AppColors.textDark),
                  onPressed: _nextLevel,
                  tooltip: 'Next Level',
                ),
              ],
            ),
          ),

          // Round indicator (e.g. 1/3)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.boardBorder),
              ),
              child: Text(
                'Round $_round / ${_currentLevel.rounds}',
                style: const TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ),

          // Controls: Mute, Haptics, Pause
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.all(4),
                constraints: const BoxConstraints(),
                icon: Icon(
                  soundMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                  color: soundMuted ? AppColors.textMuted : AppColors.leftPrimary,
                  size: 22,
                ),
                onPressed: () {
                  final newMuted = !soundMuted;
                  ref.read(soundMutedProvider.notifier).setMuted(newMuted);
                  ref.read(audioServiceProvider).setMuted(newMuted);
                },
                tooltip: soundMuted ? 'Unmute Sound' : 'Mute Sound',
              ),
              const SizedBox(width: 4),
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.all(4),
                constraints: const BoxConstraints(),
                icon: Icon(
                  hapticsEnabled ? Icons.vibration_rounded : Icons.mobile_off_rounded,
                  color: hapticsEnabled ? AppColors.accentOrange : AppColors.textMuted,
                  size: 22,
                ),
                onPressed: () {
                  final newEnabled = !hapticsEnabled;
                  ref.read(hapticsEnabledProvider.notifier).setEnabled(newEnabled);
                  ref.read(hapticsServiceProvider).setEnabled(newEnabled);
                },
                tooltip: hapticsEnabled ? 'Disable Haptics' : 'Enable Haptics',
              ),
              const SizedBox(width: 4),
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.all(4),
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.pause_circle_filled, size: 28, color: AppColors.textDark),
                onPressed: _showPauseDialog,
                tooltip: 'Pause Game',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Hint Button
          TextButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Hint: Touch both start dots and slide together to the end!'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            icon: const Icon(Icons.lightbulb_outline, color: AppColors.accentGold),
            label: const Text(
              'Hint',
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            style: TextButton.styleFrom(
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),

          // Live Touch Indicators
          Row(
            children: [
              _buildHandBadge('Left', AppColors.leftPrimary, _inkNotifier.isLeftActive),
              const SizedBox(width: 8),
              _buildHandBadge('Right', AppColors.rightPrimary, _inkNotifier.isRightActive),
            ],
          ),

          // Quick Erase Button
          ElevatedButton.icon(
            onPressed: _handleQuickErase,
            icon: const Icon(Icons.cleaning_services_rounded, size: 18, color: Colors.white),
            label: Text(
              _isErasing ? 'Auto Clear' : 'Quick Erase',
              style: const TextStyle(
                fontFamily: 'Fredoka',
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.eraseAmber,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHandBadge(String label, Color color, bool active) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: active ? color : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color, width: 2),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: active ? Colors.white : color,
        ),
      ),
    );
  }
}
