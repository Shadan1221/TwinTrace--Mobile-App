import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/service_providers.dart';
import '../../../core/providers/storage_provider.dart';
import '../../../shared/theme/app_theme.dart';
import '../../home/presentation/home_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );

    _controller.forward();
    _navigateNext();
  }

  Future<void> _navigateNext() async {
    // Read persisted settings and apply
    try {
      final storage = ref.read(storageProvider);
      final soundMuted = storage.getSoundMuted();
      final hapticsEnabled = storage.getHapticsEnabled();
      final hapticsIntensity = storage.getHapticsIntensity();

      ref.read(soundMutedProvider.notifier).setMuted(soundMuted);
      ref.read(audioServiceProvider).setMuted(soundMuted);
      ref.read(hapticsEnabledProvider.notifier).setEnabled(hapticsEnabled);
      ref.read(hapticsServiceProvider).setEnabled(hapticsEnabled);
      ref.read(hapticsIntensityProvider.notifier).setIntensity(hapticsIntensity);
      ref.read(hapticsServiceProvider).setIntensity(hapticsIntensity);
    } catch (_) {}

    await Future.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, animation, _) => FadeTransition(
          opacity: animation,
          child: const HomeScreen(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Mascot Emblem
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(25),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Center(
                  child: Text('🦉', style: TextStyle(fontSize: 64)),
                ),
              ),
              const SizedBox(height: 18),

              // App Name
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Twin',
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: AppColors.leftPrimary,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Text(
                    'Trace',
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: AppColors.rightPrimary,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // Subtitle
              const Text(
                'Mirror Draw Brain Training for Kids',
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
