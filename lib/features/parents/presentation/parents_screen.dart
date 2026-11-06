import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/engine/level_model.dart';
import '../../../core/providers/service_providers.dart';
import '../../../core/providers/storage_provider.dart';
import '../../../core/services/haptics_service.dart';
import '../../../shared/theme/app_theme.dart';
import '../../game/presentation/widgets/tutorial_overlay.dart';
import '../../levels/presentation/debug_preview_screen.dart';

class ParentsScreen extends ConsumerStatefulWidget {
  const ParentsScreen({super.key});

  @override
  ConsumerState<ParentsScreen> createState() => _ParentsScreenState();
}

class _ParentsScreenState extends ConsumerState<ParentsScreen> {
  bool _showingTutorial = false;

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Row(
            children: [
              Icon(Icons.privacy_tip_outlined, color: AppColors.leftPrimary),
              SizedBox(width: 8),
              Text(
                'Privacy Policy',
                style: TextStyle(fontFamily: 'Fredoka', fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: const SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'TwinTrace: Mirror Draw is built with utmost respect for children\'s privacy.\n\n'
                  '• Zero Data Collection: We do not collect, transmit, store, or sell any personal information or telemetry.\n\n'
                  '• 100% Offline: This app operates entirely offline without requiring internet access. No external network requests are ever made.\n\n'
                  '• No Ads & No In-App Purchases: The app contains no third-party advertisements and no hidden transactions.\n\n'
                  '• Designed for Families & COPPA Compliant: Complies fully with Google Play Families Policy Requirements and COPPA regulations.',
                  style: TextStyle(fontFamily: 'Fredoka', fontSize: 13, height: 1.4),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close', style: TextStyle(fontFamily: 'Fredoka', fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _confirmResetProgress() {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Reset All Progress?', style: TextStyle(fontFamily: 'Fredoka', fontWeight: FontWeight.bold)),
          content: const Text(
            'This will clear all stars and round history. This action cannot be undone.',
            style: TextStyle(fontFamily: 'Fredoka'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Cancel', style: TextStyle(fontFamily: 'Fredoka')),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(dialogCtx).pop();
                await ref.read(storageProvider).resetAllProgress();
                setState(() {});
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('All progress has been reset.')),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.rightPrimary),
              child: const Text('Reset', style: TextStyle(fontFamily: 'Fredoka', color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final storage = ref.watch(storageProvider);
    final soundMuted = ref.watch(soundMutedProvider);
    final hapticsEnabled = ref.watch(hapticsEnabledProvider);
    final hapticsIntensity = ref.watch(hapticsIntensityProvider);
    final tolerancePreset = storage.getTolerancePreset();
    final allUnlocked = storage.isAllUnlocked();
    final history = storage.getAllProgressHistory();

    return Stack(
      children: [
        Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textDark),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Parents Zone',
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const Spacer(),
                      // Version
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.boardBorder),
                        ),
                        child: const Text(
                          'v1.0.0',
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Content Tabs or Split Section
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left column: Settings & Controls
                        Expanded(
                          flex: 1,
                          child: Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            elevation: 2,
                            clipBehavior: Clip.antiAlias,
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: ListView(
                              children: [
                                const Text(
                                  'Game Settings',
                                  style: TextStyle(
                                    fontFamily: 'Fredoka',
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const Divider(height: 16),

                                // Tolerance Preset
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Flexible(
                                      child: Text('Tracing Tolerance', style: TextStyle(fontFamily: 'Fredoka')),
                                    ),
                                    DropdownButton<TolerancePreset>(
                                      isDense: true,
                                      value: tolerancePreset,
                                      items: TolerancePreset.values.map((preset) {
                                        return DropdownMenuItem(
                                          value: preset,
                                          child: Text(preset.label, style: const TextStyle(fontFamily: 'Fredoka')),
                                        );
                                      }).toList(),
                                      onChanged: (val) async {
                                        if (val != null) {
                                          await storage.setTolerancePreset(val);
                                          setState(() {});
                                        }
                                      },
                                    ),
                                  ],
                                ),

                                // Sound Effects
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text('Sound Effects', style: TextStyle(fontFamily: 'Fredoka')),
                                  value: !soundMuted,
                                  onChanged: (val) async {
                                    ref.read(soundMutedProvider.notifier).setMuted(!val);
                                    ref.read(audioServiceProvider).setMuted(!val);
                                    await storage.setSoundMuted(!val);
                                  },
                                ),

                                // Haptics
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text('Haptics (Vibration)', style: TextStyle(fontFamily: 'Fredoka')),
                                  value: hapticsEnabled,
                                  onChanged: (val) async {
                                    ref.read(hapticsEnabledProvider.notifier).setEnabled(val);
                                    ref.read(hapticsServiceProvider).setEnabled(val);
                                    await storage.setHapticsEnabled(val);
                                  },
                                ),

                                if (hapticsEnabled) ...[
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Flexible(
                                        child: Text('Vibration Intensity', style: TextStyle(fontFamily: 'Fredoka')),
                                      ),
                                      DropdownButton<HapticIntensity>(
                                        isDense: true,
                                        value: hapticsIntensity,
                                        items: HapticIntensity.values.map((i) {
                                          return DropdownMenuItem(
                                            value: i,
                                            child: Text(i.id.toUpperCase(), style: const TextStyle(fontFamily: 'Fredoka')),
                                          );
                                        }).toList(),
                                        onChanged: (val) async {
                                          if (val != null) {
                                            ref.read(hapticsIntensityProvider.notifier).setIntensity(val);
                                            ref.read(hapticsServiceProvider).setIntensity(val);
                                            await storage.setHapticsIntensity(val);
                                            ref.read(hapticsServiceProvider).play(HapticPattern.progressTick);
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ],

                                const Divider(height: 20),

                                // Quick Actions
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: const Icon(Icons.grid_view_rounded, color: AppColors.leftPrimary),
                                  title: const Text('Level Gallery (All 60 Levels)', style: TextStyle(fontFamily: 'Fredoka')),
                                  subtitle: const Text('Inspect & playtest any shape', style: TextStyle(fontFamily: 'Fredoka', fontSize: 11)),
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => const DebugPreviewScreen(),
                                      ),
                                    );
                                  },
                                ),
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: const Icon(Icons.school_outlined, color: AppColors.leftPrimary),
                                  title: const Text('Replay Tutorial', style: TextStyle(fontFamily: 'Fredoka')),
                                  onTap: () => setState(() => _showingTutorial = true),
                                ),
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text('Unlock All 60 Levels', style: TextStyle(fontFamily: 'Fredoka')),
                                  value: allUnlocked,
                                  onChanged: (val) async {
                                    await storage.setAllUnlocked(val);
                                    setState(() {});
                                  },
                                ),
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: const Icon(Icons.privacy_tip_outlined, color: AppColors.leftPrimary),
                                  title: const Text('Privacy Policy', style: TextStyle(fontFamily: 'Fredoka')),
                                  onTap: _showPrivacyPolicy,
                                ),
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: const Icon(Icons.delete_outline, color: AppColors.rightPrimary),
                                  title: const Text('Reset All Progress', style: TextStyle(fontFamily: 'Fredoka', color: AppColors.rightPrimary)),
                                  onTap: _confirmResetProgress,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Right column: Progress & Stats
                      Expanded(
                        flex: 1,
                        child: Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          elevation: 2,
                          clipBehavior: Clip.antiAlias,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Flexible(
                                      child: Text(
                                        'Brain Training Progress',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily: 'Fredoka',
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textDark,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${storage.getTotalStars()} Stars Earned',
                                      style: const TextStyle(
                                        fontFamily: 'Fredoka',
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.accentGold,
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(height: 16),
                                if (history.isEmpty)
                                  const Expanded(
                                    child: Center(
                                      child: Text(
                                        'No levels completed yet.\nPlay a level to see sync & accuracy trends!',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(fontFamily: 'Fredoka', color: AppColors.textMuted),
                                      ),
                                    ),
                                  )
                                else
                                  Expanded(
                                    child: ListView.separated(
                                      itemCount: history.length,
                                      separatorBuilder: (_, _) => const Divider(height: 8),
                                      itemBuilder: (context, idx) {
                                        final item = history[idx];
                                        return ListTile(
                                          dense: true,
                                          contentPadding: EdgeInsets.zero,
                                          title: Text(
                                            'Level ${item.levelId}',
                                            style: const TextStyle(fontFamily: 'Fredoka', fontWeight: FontWeight.bold),
                                          ),
                                          subtitle: Text(
                                            'Accuracy: ${item.accuracyPercentage}%  •  Two-Hand Sync: ${item.syncPercentage}%',
                                            style: const TextStyle(fontFamily: 'Fredoka', fontSize: 12),
                                          ),
                                          trailing: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: List.generate(item.stars, (_) {
                                              return const Icon(Icons.star_rounded, color: AppColors.accentGold, size: 16);
                                            }),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Replayable Tutorial
        if (_showingTutorial)
          TutorialOverlay(
            onDismiss: () => setState(() => _showingTutorial = false),
          ),
      ],
    );
  }
}
