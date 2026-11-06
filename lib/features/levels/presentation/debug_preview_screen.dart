import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/engine/level_model.dart';
import '../../../core/providers/storage_provider.dart';
import '../../../shared/theme/app_theme.dart';
import '../../game/domain/board_projection.dart';
import '../../game/domain/touch_zone.dart';
import '../../game/presentation/game_screen.dart';
import '../../game/presentation/painters/guide_painter.dart';
import '../data/level_definitions.dart';

class DebugPreviewScreen extends ConsumerStatefulWidget {
  const DebugPreviewScreen({super.key});

  @override
  ConsumerState<DebugPreviewScreen> createState() => _DebugPreviewScreenState();
}

class _DebugPreviewScreenState extends ConsumerState<DebugPreviewScreen> {
  int _filterPack = 0; // 0 = All packs
  late final List<LevelData> _allLevels;

  @override
  void initState() {
    super.initState();
    _allLevels = LevelDefinitions.getInitialLevels();
  }

  List<LevelData> get _displayLevels {
    if (_filterPack == 0) return _allLevels;
    return _allLevels.where((l) => l.pack == _filterPack).toList();
  }

  @override
  Widget build(BuildContext context) {
    final storage = ref.watch(storageProvider);
    final isAllUnlocked = storage.isAllUnlocked();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          'Level Gallery (All 60 Levels)',
          style: TextStyle(fontFamily: 'Fredoka', fontWeight: FontWeight.bold, color: AppColors.textDark),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textDark),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          Row(
            children: [
              const Text(
                'Unlock All',
                style: TextStyle(fontFamily: 'Fredoka', fontSize: 13, color: AppColors.textDark),
              ),
              Switch(
                value: isAllUnlocked,
                activeThumbColor: AppColors.leftPrimary,
                onChanged: (val) async {
                  await storage.setAllUnlocked(val);
                  setState(() {});
                },
              ),
              const SizedBox(width: 8),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Pack Filter Chips
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('All 60', 0),
                  const SizedBox(width: 8),
                  _buildFilterChip('💧 Pack 1: Gentle Waters', 1),
                  const SizedBox(width: 8),
                  _buildFilterChip('⛰️ Pack 2: Mountains', 2),
                  const SizedBox(width: 8),
                  _buildFilterChip('🌿 Pack 3: Loops', 3),
                  const SizedBox(width: 8),
                  _buildFilterChip('✨ Pack 4: Spirals', 4),
                  const SizedBox(width: 8),
                  _buildFilterChip('🧩 Pack 5: Mazes', 5),
                ],
              ),
            ),
          ),

          // Grid of level cards
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              physics: const BouncingScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 1.35,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: _displayLevels.length,
              itemBuilder: (context, index) {
                final level = _displayLevels[index];
                return _buildLevelCard(level);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, int pack) {
    final isSelected = _filterPack == pack;
    return ChoiceChip(
      showCheckmark: false,
      label: Text(
        label,
        style: TextStyle(
          fontFamily: 'Fredoka',
          fontWeight: FontWeight.bold,
          fontSize: 13,
          color: isSelected ? Colors.white : AppColors.textDark,
        ),
      ),
      selected: isSelected,
      selectedColor: AppColors.leftPrimary,
      backgroundColor: AppColors.boardSurface,
      onSelected: (_) => setState(() => _filterPack = pack),
    );
  }

  Widget _buildLevelCard(LevelData level) {
    return Material(
      color: Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => GameScreen(initialLevelId: level.id),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header: Level Number, Title, Stars
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.leftLight.withAlpha(80),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '#${level.id}',
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: AppColors.leftPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      level.title,
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: AppColors.textDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(
                      level.stars,
                      (_) => const Icon(Icons.star_rounded, color: AppColors.accentGold, size: 14),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // Mini Dual Board Preview
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.boardSurface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.boardBorder, width: 1.5),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final boardRect = Rect.fromLTWH(0, 0, constraints.maxWidth, constraints.maxHeight);
                      final projection = BoardProjection(boardRect);

                      final leftPath = projection.commandsToFlutterPath(level.leftCommands, TouchZone.left);
                      final rightPath = projection.commandsToFlutterPath(level.rightCommands, TouchZone.right);
                      final leftStart = projection.virtualToScreen(level.leftStartDot, TouchZone.left);
                      final leftEnd = projection.virtualToScreen(level.leftEndDot, TouchZone.left);
                      final rightStart = projection.virtualToScreen(level.rightStartDot, TouchZone.right);
                      final rightEnd = projection.virtualToScreen(level.rightEndDot, TouchZone.right);

                      return CustomPaint(
                        size: Size(constraints.maxWidth, constraints.maxHeight),
                        painter: GuidePainter(
                          boardRect: boardRect,
                          leftGuidePath: leftPath,
                          rightGuidePath: rightPath,
                          leftStartDot: leftStart,
                          leftEndDot: leftEnd,
                          rightStartDot: rightStart,
                          rightEndDot: rightEnd,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

