import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/storage_provider.dart';
import '../../../shared/theme/app_theme.dart';
import '../../game/presentation/game_screen.dart';

class LevelSelectScreen extends ConsumerStatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  ConsumerState<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends ConsumerState<LevelSelectScreen> {
  int _selectedPack = 1;

  final List<({int pack, String name, String emoji, int baseStars})> _packs = const [
    (pack: 1, name: 'Gentle Waters', emoji: '💧', baseStars: 1),
    (pack: 2, name: 'Mountain Climbers', emoji: '⛰️', baseStars: 2),
    (pack: 3, name: 'Meadow Loops', emoji: '🌿', baseStars: 3),
    (pack: 4, name: 'Cosmic Spirals', emoji: '✨', baseStars: 4),
    (pack: 5, name: 'Wonder Mazes', emoji: '🧩', baseStars: 5),
  ];

  @override
  Widget build(BuildContext context) {
    final storage = ref.watch(storageProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
          child: Column(
            children: [
              // Header with Back button and Pack selector
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textDark),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Select Level',
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const Spacer(),
                  // Total stars
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(10),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.star_rounded, color: AppColors.accentGold, size: 22),
                        const SizedBox(width: 6),
                        Text(
                          '${storage.getTotalStars()} / 180',
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Pack Selector Tabs
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _packs.map((p) {
                    final isSelected = p.pack == _selectedPack;
                    final isUnlocked = storage.isPackUnlocked(p.pack);

                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        showCheckmark: false,
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(p.emoji, style: const TextStyle(fontSize: 16)),
                            const SizedBox(width: 6),
                            Text(
                              p.name,
                              style: TextStyle(
                                fontFamily: 'Fredoka',
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.white : AppColors.textDark,
                              ),
                            ),
                            if (!isUnlocked) ...[
                              const SizedBox(width: 6),
                              const Icon(Icons.lock_rounded, size: 14, color: AppColors.textMuted),
                            ],
                          ],
                        ),
                        selected: isSelected,
                        selectedColor: AppColors.leftPrimary,
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        onSelected: (selected) {
                          if (isUnlocked) {
                            setState(() => _selectedPack = p.pack);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Pack ${p.pack} unlocks after getting 24 stars in Pack ${p.pack - 1}!',
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),

              // 12 Level Grid for current pack
              Expanded(
                child: _buildLevelGrid(storage),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLevelGrid(dynamic storage) {
    final startLevel = (_selectedPack - 1) * 12 + 1;

    return GridView.builder(
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 6,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.25,
      ),
      itemCount: 12,
      itemBuilder: (context, index) {
        final levelId = startLevel + index;
        final isUnlocked = storage.isLevelUnlocked(levelId);
        final starsWon = storage.getStarsForLevel(levelId);

        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: isUnlocked
                ? () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => GameScreen(initialLevelId: levelId),
                      ),
                    );
                  }
                : () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Complete Level ${levelId - 1} to unlock this level!'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
            child: Container(
              decoration: BoxDecoration(
                color: isUnlocked ? Colors.white : Colors.white.withAlpha(120),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isUnlocked ? AppColors.boardBorder : Colors.transparent,
                  width: 2,
                ),
                boxShadow: isUnlocked
                    ? [
                        BoxShadow(
                          color: Colors.black.withAlpha(10),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!isUnlocked)
                    const Icon(Icons.lock_rounded, color: AppColors.textMuted, size: 24)
                  else ...[
                    Text(
                      '$levelId',
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (starIdx) {
                        final filled = starIdx < starsWon;
                        return Icon(
                          filled ? Icons.star_rounded : Icons.star_outline_rounded,
                          size: 14,
                          color: filled ? AppColors.accentGold : AppColors.textMuted,
                        );
                      }),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

