import 'package:flutter/material.dart';
import '../../../../shared/theme/app_theme.dart';

class TutorialOverlay extends StatefulWidget {
  final VoidCallback onDismiss;

  const TutorialOverlay({super.key, required this.onDismiss});

  @override
  State<TutorialOverlay> createState() => _TutorialOverlayState();
}

class _TutorialOverlayState extends State<TutorialOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _handProgress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();

    _handProgress = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutSine,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withAlpha(160),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 460),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24.0),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(50),
                blurRadius: 16.0,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Mascot & Title
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('🦉', style: TextStyle(fontSize: 28)),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'How to Play TwinTrace',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Animated Demonstration Box
              Container(
                height: 140,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.boardBorder, width: 2),
                ),
                child: AnimatedBuilder(
                  animation: _handProgress,
                  builder: (context, child) {
                    final t = _handProgress.value;
                    // Mirror animation: left moves left->right arc, right moves right->left arc
                    final leftX = 80.0 + (t * 120.0);
                    final leftY = 40.0 + (1.0 - (2.0 * t - 1.0).abs()) * 50.0;

                    final rightX = 400.0 - (t * 120.0);
                    final rightY = leftY;

                    return Stack(
                      children: [
                        // Center dashed line
                        const Center(
                          child: VerticalDivider(
                            color: AppColors.divider,
                            thickness: 2,
                            indent: 12,
                            endIndent: 12,
                          ),
                        ),

                        // Left Ghost Hand
                        Positioned(
                          left: leftX,
                          top: leftY,
                          child: _buildGhostFinger(
                            'Left',
                            AppColors.leftPrimary,
                            Icons.touch_app_rounded,
                          ),
                        ),

                        // Right Ghost Hand
                        Positioned(
                          left: rightX,
                          top: rightY,
                          child: _buildGhostFinger(
                            'Right',
                            AppColors.rightPrimary,
                            Icons.touch_app_rounded,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // 3 Steps
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _TutorialStep(num: '1', text: 'Touch Dots'),
                  _TutorialStep(num: '2', text: 'Trace Together'),
                  _TutorialStep(num: '3', text: 'Scrub & Erase'),
                ],
              ),
              const SizedBox(height: 20),

              // Dismiss Button
              ElevatedButton(
                onPressed: widget.onDismiss,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentGreen,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 12),
                  elevation: 4,
                ),
                child: const Text(
                  "Let's Play!",
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGhostFinger(String label, Color color, IconData icon) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withAlpha(220),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withAlpha(120),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color, width: 1.5),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _TutorialStep extends StatelessWidget {
  final String num;
  final String text;

  const _TutorialStep({required this.num, required this.text});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: AppColors.accentGold,
          child: Text(
            num,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          text,
          style: const TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
          ),
        ),
      ],
    );
  }
}
