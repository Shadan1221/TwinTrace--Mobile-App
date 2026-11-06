import 'package:flutter/material.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../core/engine/level_model.dart';
import '../../../core/engine/scoring_engine.dart';
import '../../levels/presentation/level_select_screen.dart';
import 'game_screen.dart';

class ResultScreen extends StatelessWidget {
  final LevelData level;
  final RoundScore score;

  const ResultScreen({
    super.key,
    required this.level,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    final mascotPhrase = switch (score.stars) {
      3 => 'Superstar! Perfect Bilateral Sync! 🌟',
      2 => 'Wonderful Focus & Two-Hand Balance! 👏',
      _ => 'Great Job! Practice Makes Perfect! 🌱',
    };

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 520),
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(20),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Mascot & Title
                const Text('🦉', style: TextStyle(fontSize: 44)),
                const SizedBox(height: 6),
                Text(
                  'Level ${level.id} Completed!',
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                Text(
                  mascotPhrase,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 12),

                // Stars display (1, 2, or 3)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (idx) {
                    final filled = idx < score.stars;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Icon(
                        filled ? Icons.star_rounded : Icons.star_outline_rounded,
                        color: filled ? AppColors.accentGold : AppColors.textMuted,
                        size: 56,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 14),

                // Accuracy & Sync Stats
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatPill('Accuracy', '${score.accuracyPercentage}%', AppColors.leftPrimary, Icons.track_changes),
                    _buildStatPill('Two-Hand Sync', '${score.syncPercentage}%', AppColors.rightPrimary, Icons.sync_alt),
                  ],
                ),
                const SizedBox(height: 20),

                // Action buttons: Replay, Levels, Next
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    // Levels
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => const LevelSelectScreen()),
                        );
                      },
                      icon: const Icon(Icons.grid_view_rounded, size: 20, color: AppColors.textDark),
                      label: const Text('Levels', style: TextStyle(fontFamily: 'Fredoka', fontWeight: FontWeight.bold, color: AppColors.textDark)),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      ),
                    ),

                    // Replay
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => GameScreen(initialLevelId: level.id)),
                        );
                      },
                      icon: const Icon(Icons.refresh_rounded, size: 20, color: AppColors.textDark),
                      label: const Text('Replay', style: TextStyle(fontFamily: 'Fredoka', fontWeight: FontWeight.bold, color: AppColors.textDark)),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      ),
                    ),

                    // Next Level
                    ElevatedButton.icon(
                      onPressed: () {
                        final nextId = (level.id % 60) + 1;
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => GameScreen(initialLevelId: nextId)),
                        );
                      },
                      icon: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                      label: const Text(
                        'Next Level',
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accentGreen,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        elevation: 4,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatPill(String title, String val, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontFamily: 'Fredoka', fontSize: 11, color: AppColors.textMuted),
              ),
              Text(
                val,
                style: TextStyle(fontFamily: 'Fredoka', fontSize: 18, fontWeight: FontWeight.bold, color: color),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
