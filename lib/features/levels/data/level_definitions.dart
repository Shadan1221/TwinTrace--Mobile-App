import 'dart:math' as math;
import '../../../core/engine/geometry.dart';
import '../../../core/engine/level_model.dart';
import '../../../core/engine/path_command.dart';

class LevelDefinitions {
  static List<LevelData>? _cachedLevels;

  static List<LevelData> getInitialLevels() {
    _cachedLevels ??= _buildAllLevels();
    return _cachedLevels!;
  }

  static List<LevelData> _buildAllLevels() {
    return [
      // -----------------------------------------------------------------------
      // PACK 1: Gentle Waters (Levels 1–12, 1-Star, Tolerance: 0.055)
      // Arches, gentle semicircles, soft slopes, flowing waves.
      // -----------------------------------------------------------------------
      _level(
        id: 1, pack: 1, title: 'Gentle Arch', stars: 1, tolerance: 0.055,
        left: [
          const MoveTo(Vec2(650, 200)),
          const CubicTo(cp1: Vec2(400, 200), cp2: Vec2(250, 450), to: Vec2(250, 750)),
        ],
      ),
      _level(
        id: 2, pack: 1, title: 'Rainbow Dome', stars: 1, tolerance: 0.055,
        left: [
          const MoveTo(Vec2(750, 750)),
          const CubicTo(cp1: Vec2(750, 280), cp2: Vec2(250, 280), to: Vec2(250, 750)),
        ],
      ),
      _level(
        id: 3, pack: 1, title: 'Mountain Slope', stars: 1, tolerance: 0.055,
        left: [
          const MoveTo(Vec2(750, 220)),
          const QuadTo(cp: Vec2(450, 450), to: Vec2(250, 780)),
        ],
      ),
      _level(
        id: 4, pack: 1, title: 'Ocean Wave', stars: 1, tolerance: 0.055,
        left: [
          const MoveTo(Vec2(250, 300)),
          const CubicTo(cp1: Vec2(450, 200), cp2: Vec2(650, 400), to: Vec2(500, 550)),
          const CubicTo(cp1: Vec2(350, 700), cp2: Vec2(550, 850), to: Vec2(750, 750)),
        ],
      ),
      _level(
        id: 5, pack: 1, title: 'Water Drop', stars: 1, tolerance: 0.055,
        left: [
          const MoveTo(Vec2(500, 220)),
          const CubicTo(cp1: Vec2(220, 420), cp2: Vec2(220, 680), to: Vec2(500, 780)),
          const CubicTo(cp1: Vec2(780, 680), cp2: Vec2(780, 420), to: Vec2(500, 260)),
        ],
      ),
      _level(
        id: 6, pack: 1, title: 'Flowing Stream', stars: 1, tolerance: 0.055,
        left: [
          const MoveTo(Vec2(350, 200)),
          const CubicTo(cp1: Vec2(750, 350), cp2: Vec2(250, 650), to: Vec2(650, 800)),
        ],
      ),
      _level(
        id: 7, pack: 1, title: 'River Bend', stars: 1, tolerance: 0.055,
        left: [
          const MoveTo(Vec2(700, 280)),
          const CubicTo(cp1: Vec2(700, 750), cp2: Vec2(300, 750), to: Vec2(300, 280)),
        ],
      ),
      _level(
        id: 8, pack: 1, title: 'Crescent Pond', stars: 1, tolerance: 0.055,
        left: [
          const MoveTo(Vec2(400, 220)),
          const CubicTo(cp1: Vec2(180, 400), cp2: Vec2(180, 650), to: Vec2(400, 780)),
          const CubicTo(cp1: Vec2(280, 650), cp2: Vec2(280, 400), to: Vec2(650, 500)),
        ],
      ),
      _level(
        id: 9, pack: 1, title: 'Double Ripple', stars: 1, tolerance: 0.055,
        left: createSineWave(startX: 200, startY: 500, length: 600, amplitude: 130, cycles: 2),
      ),
      _level(
        id: 10, pack: 1, title: 'Waterfall Glide', stars: 1, tolerance: 0.055,
        left: [
          const MoveTo(Vec2(300, 200)),
          const LineTo(Vec2(300, 520)),
          const CubicTo(cp1: Vec2(300, 720), cp2: Vec2(520, 780), to: Vec2(750, 780)),
        ],
      ),
      _level(
        id: 11, pack: 1, title: 'Lillypad Oval', stars: 1, tolerance: 0.055,
        left: createArc(
          center: const Vec2(500, 500),
          radiusX: 260,
          radiusY: 260,
          startAngleRad: math.pi * 0.5,
          sweepAngleRad: math.pi * 1.85,
          segments: 16,
        ),
      ),
      _level(
        id: 12, pack: 1, title: 'Bell Bridge', stars: 1, tolerance: 0.055,
        left: [
          const MoveTo(Vec2(200, 750)),
          const CubicTo(cp1: Vec2(350, 750), cp2: Vec2(400, 250), to: Vec2(500, 250)),
          const CubicTo(cp1: Vec2(600, 250), cp2: Vec2(650, 750), to: Vec2(800, 750)),
        ],
      ),

      // -----------------------------------------------------------------------
      // PACK 2: Mountain Climbers (Levels 13–24, 2-Stars, Tolerance: 0.050)
      // Zigzags, sharp turns, staircases, triangular peaks, square waves.
      // -----------------------------------------------------------------------
      _level(
        id: 13, pack: 2, title: 'Mountain Ridge', stars: 2, tolerance: 0.050,
        left: [
          const MoveTo(Vec2(200, 750)),
          const LineTo(Vec2(500, 250)),
          const LineTo(Vec2(800, 750)),
        ],
      ),
      _level(
        id: 14, pack: 2, title: 'Triple Peaks', stars: 2, tolerance: 0.050,
        left: [
          const MoveTo(Vec2(180, 750)),
          const LineTo(Vec2(280, 320)),
          const LineTo(Vec2(380, 650)),
          const LineTo(Vec2(500, 250)),
          const LineTo(Vec2(620, 650)),
          const LineTo(Vec2(720, 320)),
          const LineTo(Vec2(820, 750)),
        ],
      ),
      _level(
        id: 15, pack: 2, title: 'Giant Staircase', stars: 2, tolerance: 0.050,
        left: [
          const MoveTo(Vec2(200, 750)),
          const LineTo(Vec2(350, 750)),
          const LineTo(Vec2(350, 600)),
          const LineTo(Vec2(500, 600)),
          const LineTo(Vec2(500, 450)),
          const LineTo(Vec2(650, 450)),
          const LineTo(Vec2(650, 300)),
          const LineTo(Vec2(800, 300)),
        ],
      ),
      _level(
        id: 16, pack: 2, title: 'Stepping Stones', stars: 2, tolerance: 0.050,
        left: [
          const MoveTo(Vec2(200, 250)),
          const LineTo(Vec2(350, 250)),
          const LineTo(Vec2(350, 400)),
          const LineTo(Vec2(500, 400)),
          const LineTo(Vec2(500, 550)),
          const LineTo(Vec2(650, 550)),
          const LineTo(Vec2(650, 700)),
          const LineTo(Vec2(800, 700)),
        ],
      ),
      _level(
        id: 17, pack: 2, title: 'Castle Battlement', stars: 2, tolerance: 0.050,
        left: [
          const MoveTo(Vec2(180, 650)),
          const LineTo(Vec2(280, 650)),
          const LineTo(Vec2(280, 350)),
          const LineTo(Vec2(420, 350)),
          const LineTo(Vec2(420, 650)),
          const LineTo(Vec2(560, 650)),
          const LineTo(Vec2(560, 350)),
          const LineTo(Vec2(700, 350)),
          const LineTo(Vec2(700, 650)),
          const LineTo(Vec2(820, 650)),
        ],
      ),
      _level(
        id: 18, pack: 2, title: 'Lightning Bolt', stars: 2, tolerance: 0.050,
        left: [
          const MoveTo(Vec2(350, 220)),
          const LineTo(Vec2(650, 220)),
          const LineTo(Vec2(320, 500)),
          const LineTo(Vec2(680, 500)),
          const LineTo(Vec2(400, 800)),
        ],
      ),
      _level(
        id: 19, pack: 2, title: 'Canyon Dip', stars: 2, tolerance: 0.050,
        left: [
          const MoveTo(Vec2(200, 300)),
          const LineTo(Vec2(350, 720)),
          const LineTo(Vec2(650, 720)),
          const LineTo(Vec2(800, 300)),
        ],
      ),
      _level(
        id: 20, pack: 2, title: 'Sawtooth Ridge', stars: 2, tolerance: 0.050,
        left: [
          const MoveTo(Vec2(200, 700)),
          const LineTo(Vec2(200, 350)),
          const LineTo(Vec2(400, 700)),
          const LineTo(Vec2(400, 350)),
          const LineTo(Vec2(600, 700)),
          const LineTo(Vec2(600, 350)),
          const LineTo(Vec2(800, 700)),
        ],
      ),
      _level(
        id: 21, pack: 2, title: 'Switchback Trail', stars: 2, tolerance: 0.050,
        left: [
          const MoveTo(Vec2(200, 250)),
          const LineTo(Vec2(750, 250)),
          const LineTo(Vec2(750, 500)),
          const LineTo(Vec2(250, 500)),
          const LineTo(Vec2(250, 750)),
          const LineTo(Vec2(800, 750)),
        ],
      ),
      _level(
        id: 22, pack: 2, title: 'Diamond Peak', stars: 2, tolerance: 0.050,
        left: [
          const MoveTo(Vec2(500, 200)),
          const LineTo(Vec2(250, 500)),
          const LineTo(Vec2(500, 800)),
          const LineTo(Vec2(750, 500)),
          const LineTo(Vec2(500, 240)),
        ],
      ),
      _level(
        id: 23, pack: 2, title: 'Stepped Pyramid', stars: 2, tolerance: 0.050,
        left: [
          const MoveTo(Vec2(180, 750)),
          const LineTo(Vec2(280, 750)),
          const LineTo(Vec2(280, 550)),
          const LineTo(Vec2(380, 550)),
          const LineTo(Vec2(380, 350)),
          const LineTo(Vec2(620, 350)),
          const LineTo(Vec2(620, 550)),
          const LineTo(Vec2(720, 550)),
          const LineTo(Vec2(720, 750)),
          const LineTo(Vec2(820, 750)),
        ],
      ),
      _level(
        id: 24, pack: 2, title: 'Alpine Crest', stars: 2, tolerance: 0.050,
        left: [
          const MoveTo(Vec2(180, 700)),
          const LineTo(Vec2(300, 360)),
          const LineTo(Vec2(400, 580)),
          const LineTo(Vec2(500, 220)),
          const LineTo(Vec2(600, 600)),
          const LineTo(Vec2(700, 380)),
          const LineTo(Vec2(820, 700)),
        ],
      ),

      // -----------------------------------------------------------------------
      // PACK 3: Meadow Loops (Levels 25–36, 3-Stars, Tolerance: 0.045)
      // Single loops, figure-8s, infinity, rounded squares, flower petals, hearts.
      // -----------------------------------------------------------------------
      _level(
        id: 25, pack: 3, title: 'Meadow Loop', stars: 3, tolerance: 0.045,
        left: [
          const MoveTo(Vec2(200, 700)),
          const LineTo(Vec2(400, 700)),
          const CubicTo(cp1: Vec2(750, 700), cp2: Vec2(750, 280), to: Vec2(500, 280)),
          const CubicTo(cp1: Vec2(250, 280), cp2: Vec2(350, 700), to: Vec2(600, 700)),
          const LineTo(Vec2(800, 700)),
        ],
      ),
      _level(
        id: 26, pack: 3, title: 'Figure Eight', stars: 3, tolerance: 0.045,
        left: createFigureEight(center: const Vec2(500, 500), radiusX: 250, radiusY: 260),
      ),
      _level(
        id: 27, pack: 3, title: 'Infinity Knot', stars: 3, tolerance: 0.045,
        left: createHorizontalLemniscate(center: const Vec2(500, 500), radiusX: 280, radiusY: 180),
      ),
      _level(
        id: 28, pack: 3, title: 'Clover Petals', stars: 3, tolerance: 0.045,
        left: [
          const MoveTo(Vec2(500, 750)),
          const CubicTo(cp1: Vec2(500, 550), cp2: Vec2(200, 650), to: Vec2(220, 450)),
          const CubicTo(cp1: Vec2(240, 250), cp2: Vec2(480, 300), to: Vec2(500, 500)),
          const CubicTo(cp1: Vec2(520, 300), cp2: Vec2(760, 250), to: Vec2(780, 450)),
          const CubicTo(cp1: Vec2(800, 650), cp2: Vec2(500, 550), to: Vec2(500, 750)),
        ],
      ),
      _level(
        id: 29, pack: 3, title: 'Butterfly Wing', stars: 3, tolerance: 0.045,
        left: [
          const MoveTo(Vec2(500, 500)),
          // Upper wing
          const CubicTo(cp1: Vec2(250, 200), cp2: Vec2(750, 180), to: Vec2(700, 380)),
          const CubicTo(cp1: Vec2(660, 500), cp2: Vec2(520, 500), to: Vec2(500, 500)),
          // Lower wing
          const CubicTo(cp1: Vec2(720, 520), cp2: Vec2(700, 750), to: Vec2(550, 780)),
          const CubicTo(cp1: Vec2(400, 800), cp2: Vec2(480, 550), to: Vec2(500, 500)),
        ],
      ),
      _level(
        id: 30, pack: 3, title: 'Ribbon Twirl', stars: 3, tolerance: 0.045,
        left: [
          const MoveTo(Vec2(180, 650)),
          // First loop
          const CubicTo(cp1: Vec2(350, 650), cp2: Vec2(450, 250), to: Vec2(350, 250)),
          const CubicTo(cp1: Vec2(250, 250), cp2: Vec2(280, 650), to: Vec2(480, 650)),
          // Second loop
          const CubicTo(cp1: Vec2(650, 650), cp2: Vec2(750, 250), to: Vec2(650, 250)),
          const CubicTo(cp1: Vec2(550, 250), cp2: Vec2(580, 650), to: Vec2(820, 650)),
        ],
      ),
      _level(
        id: 31, pack: 3, title: 'Rounded Square', stars: 3, tolerance: 0.045,
        left: [
          const MoveTo(Vec2(350, 250)),
          const LineTo(Vec2(650, 250)),
          const QuadTo(cp: Vec2(750, 250), to: Vec2(750, 350)),
          const LineTo(Vec2(750, 650)),
          const QuadTo(cp: Vec2(750, 750), to: Vec2(650, 750)),
          const LineTo(Vec2(350, 750)),
          const QuadTo(cp: Vec2(250, 750), to: Vec2(250, 650)),
          const LineTo(Vec2(250, 350)),
          const QuadTo(cp: Vec2(250, 250), to: Vec2(350, 250)),
        ],
      ),
      _level(
        id: 32, pack: 3, title: 'Sweet Heart', stars: 3, tolerance: 0.045,
        left: [
          const MoveTo(Vec2(500, 750)),
          const CubicTo(cp1: Vec2(250, 550), cp2: Vec2(200, 280), to: Vec2(380, 240)),
          const CubicTo(cp1: Vec2(460, 220), cp2: Vec2(490, 320), to: Vec2(500, 360)),
          const CubicTo(cp1: Vec2(510, 320), cp2: Vec2(540, 220), to: Vec2(620, 240)),
          const CubicTo(cp1: Vec2(800, 280), cp2: Vec2(750, 550), to: Vec2(500, 750)),
        ],
      ),
      _level(
        id: 33, pack: 3, title: 'Pretzel Twist', stars: 3, tolerance: 0.045,
        left: [
          const MoveTo(Vec2(300, 700)),
          const CubicTo(cp1: Vec2(200, 500), cp2: Vec2(350, 250), to: Vec2(500, 250)),
          const CubicTo(cp1: Vec2(650, 250), cp2: Vec2(800, 500), to: Vec2(700, 700)),
          const CubicTo(cp1: Vec2(600, 900), cp2: Vec2(400, 500), to: Vec2(500, 450)),
          const CubicTo(cp1: Vec2(600, 400), cp2: Vec2(400, 900), to: Vec2(300, 700)),
        ],
      ),
      _level(
        id: 34, pack: 3, title: 'Triple Petal', stars: 3, tolerance: 0.045,
        left: [
          const MoveTo(Vec2(500, 500)),
          // Petal 1 (top)
          const CubicTo(cp1: Vec2(350, 200), cp2: Vec2(650, 200), to: Vec2(500, 500)),
          // Petal 2 (bottom right)
          const CubicTo(cp1: Vec2(750, 450), cp2: Vec2(650, 780), to: Vec2(500, 500)),
          // Petal 3 (bottom left)
          const CubicTo(cp1: Vec2(350, 780), cp2: Vec2(250, 450), to: Vec2(500, 500)),
        ],
      ),
      _level(
        id: 35, pack: 3, title: 'Little Fish', stars: 3, tolerance: 0.045,
        left: [
          const MoveTo(Vec2(750, 320)),
          const CubicTo(cp1: Vec2(550, 250), cp2: Vec2(250, 350), to: Vec2(250, 500)),
          const CubicTo(cp1: Vec2(250, 650), cp2: Vec2(550, 750), to: Vec2(750, 680)),
          const LineTo(Vec2(750, 320)),
        ],
      ),
      _level(
        id: 36, pack: 3, title: 'Double Dip', stars: 3, tolerance: 0.045,
        left: [
          const MoveTo(Vec2(180, 400)),
          const CubicTo(cp1: Vec2(280, 750), cp2: Vec2(420, 750), to: Vec2(500, 400)),
          const CubicTo(cp1: Vec2(580, 150), cp2: Vec2(720, 150), to: Vec2(820, 400)),
        ],
      ),

      // -----------------------------------------------------------------------
      // PACK 4: Cosmic Spirals (Levels 37–48, 4-Stars, Tolerance: 0.042)
      // Inward spirals, expanding coils, S-curves, whirlpools, vortexes.
      // -----------------------------------------------------------------------
      _level(
        id: 37, pack: 4, title: 'Galaxy Spiral', stars: 4, tolerance: 0.042,
        left: createSpiral(
          center: const Vec2(500, 500),
          startRadius: 280,
          endRadius: 90,
          startAngleRad: 0,
          totalAngleRad: math.pi * 2.5,
          segments: 36,
        ),
      ),
      _level(
        id: 38, pack: 4, title: 'Inward Whirlpool', stars: 4, tolerance: 0.042,
        left: createSpiral(
          center: const Vec2(500, 500),
          startRadius: 300,
          endRadius: 70,
          startAngleRad: math.pi * 0.5,
          totalAngleRad: math.pi * 3.5,
          segments: 44,
        ),
      ),
      _level(
        id: 39, pack: 4, title: 'Outward Nova', stars: 4, tolerance: 0.042,
        left: createSpiral(
          center: const Vec2(500, 500),
          startRadius: 70,
          endRadius: 290,
          startAngleRad: 0,
          totalAngleRad: math.pi * 3.0,
          segments: 40,
        ),
      ),
      _level(
        id: 40, pack: 4, title: 'Dual Galaxy', stars: 4, tolerance: 0.042,
        left: [
          ...createSpiral(
            center: const Vec2(500, 350),
            startRadius: 80,
            endRadius: 180,
            startAngleRad: math.pi,
            totalAngleRad: math.pi * 2.0,
            segments: 24,
          ),
          ...createSpiral(
            center: const Vec2(500, 650),
            startRadius: 180,
            endRadius: 70,
            startAngleRad: 0,
            totalAngleRad: -math.pi * 2.0,
            segments: 24,
          ).sublist(1), // omit first MoveTo to continue seamlessly
        ],
      ),
      _level(
        id: 41, pack: 4, title: 'Nautilus Shell', stars: 4, tolerance: 0.042,
        left: createLogSpiral(
          center: const Vec2(500, 500),
          startRadius: 50,
          growthRate: 0.22,
          totalAngleRad: math.pi * 3.2,
          segments: 40,
        ),
      ),
      _level(
        id: 42, pack: 4, title: 'Concentric Orbits', stars: 4, tolerance: 0.042,
        left: [
          // Outer arc
          ...createArc(
            center: const Vec2(500, 500),
            radiusX: 280,
            radiusY: 280,
            startAngleRad: -math.pi * 0.5,
            sweepAngleRad: math.pi,
            segments: 14,
          ),
          // Bridge inward
          const LineTo(Vec2(500, 680)),
          // Inner arc
          ...createArc(
            center: const Vec2(500, 500),
            radiusX: 180,
            radiusY: 180,
            startAngleRad: math.pi * 0.5,
            sweepAngleRad: -math.pi,
            segments: 14,
          ).sublist(1),
        ],
      ),
      _level(
        id: 43, pack: 4, title: 'Comet Tail', stars: 4, tolerance: 0.042,
        left: [
          const MoveTo(Vec2(200, 200)),
          const CubicTo(cp1: Vec2(400, 200), cp2: Vec2(750, 300), to: Vec2(750, 550)),
          ...createSpiral(
            center: const Vec2(550, 600),
            startRadius: 200,
            endRadius: 60,
            startAngleRad: 0,
            totalAngleRad: math.pi * 2.0,
            segments: 24,
          ).sublist(1),
        ],
      ),
      _level(
        id: 44, pack: 4, title: 'Solar Flare', stars: 4, tolerance: 0.042,
        left: [
          const MoveTo(Vec2(250, 750)),
          const CubicTo(cp1: Vec2(250, 450), cp2: Vec2(400, 250), to: Vec2(600, 250)),
          ...createSpiral(
            center: const Vec2(600, 380),
            startRadius: 130,
            endRadius: 40,
            startAngleRad: -math.pi * 0.5,
            totalAngleRad: math.pi * 2.2,
            segments: 24,
          ).sublist(1),
        ],
      ),
      _level(
        id: 45, pack: 4, title: 'Planet Ring', stars: 4, tolerance: 0.042,
        left: createArc(
          center: const Vec2(500, 500),
          radiusX: 300,
          radiusY: 140,
          startAngleRad: 0,
          sweepAngleRad: math.pi * 1.95,
          segments: 24,
        ),
      ),
      _level(
        id: 46, pack: 4, title: 'Cosmic Serpent', stars: 4, tolerance: 0.042,
        left: createSineWave(startX: 200, startY: 500, length: 600, amplitude: 160, cycles: 3),
      ),
      _level(
        id: 47, pack: 4, title: 'Wormhole Coil', stars: 4, tolerance: 0.042,
        left: createSpiral(
          center: const Vec2(500, 500),
          startRadius: 290,
          endRadius: 50,
          startAngleRad: -math.pi * 0.25,
          totalAngleRad: math.pi * 4.2,
          segments: 50,
        ),
      ),
      _level(
        id: 48, pack: 4, title: 'Nebula Vortex', stars: 4, tolerance: 0.042,
        left: createSpiral(
          center: const Vec2(500, 500),
          startRadius: 50,
          endRadius: 280,
          startAngleRad: 0,
          totalAngleRad: -math.pi * 4.0,
          segments: 50,
        ),
      ),

      // -----------------------------------------------------------------------
      // PACK 5: Wonder Mazes (Levels 49–60, 5-Stars, Tolerance: 0.040)
      // Geometric stars, labyrinth corridors, intricate multi-segment challenges.
      // -----------------------------------------------------------------------
      _level(
        id: 49, pack: 5, title: 'Classic Labyrinth', stars: 5, tolerance: 0.040,
        left: [
          const MoveTo(Vec2(200, 200)),
          const LineTo(Vec2(800, 200)),
          const LineTo(Vec2(800, 800)),
          const LineTo(Vec2(250, 800)),
          const LineTo(Vec2(250, 300)),
          const LineTo(Vec2(720, 300)),
          const LineTo(Vec2(720, 720)),
          const LineTo(Vec2(350, 720)),
          const LineTo(Vec2(350, 420)),
          const LineTo(Vec2(620, 420)),
          const LineTo(Vec2(620, 600)),
          const LineTo(Vec2(480, 600)),
        ],
      ),
      _level(
        id: 50, pack: 5, title: 'Star Navigator', stars: 5, tolerance: 0.040,
        left: createStar(
          center: const Vec2(500, 500),
          outerRadius: 280,
          innerRadius: 130,
          points: 5,
        ),
      ),
      _level(
        id: 51, pack: 5, title: 'Key Meander', stars: 5, tolerance: 0.040,
        left: [
          const MoveTo(Vec2(200, 250)),
          const LineTo(Vec2(400, 250)),
          const LineTo(Vec2(400, 450)),
          const LineTo(Vec2(250, 450)),
          const LineTo(Vec2(250, 650)),
          const LineTo(Vec2(500, 650)),
          const LineTo(Vec2(500, 250)),
          const LineTo(Vec2(750, 250)),
          const LineTo(Vec2(750, 500)),
          const LineTo(Vec2(600, 500)),
          const LineTo(Vec2(600, 750)),
          const LineTo(Vec2(800, 750)),
        ],
      ),
      _level(
        id: 52, pack: 5, title: 'Greek Key', stars: 5, tolerance: 0.040,
        left: [
          const MoveTo(Vec2(200, 700)),
          const LineTo(Vec2(200, 300)),
          const LineTo(Vec2(700, 300)),
          const LineTo(Vec2(700, 700)),
          const LineTo(Vec2(400, 700)),
          const LineTo(Vec2(400, 450)),
          const LineTo(Vec2(550, 450)),
          const LineTo(Vec2(550, 580)),
        ],
      ),
      _level(
        id: 53, pack: 5, title: 'Hexagon Track', stars: 5, tolerance: 0.040,
        left: createRegularPolygon(
          center: const Vec2(500, 500),
          radius: 270,
          sides: 6,
        ),
      ),
      _level(
        id: 54, pack: 5, title: 'Square Maze', stars: 5, tolerance: 0.040,
        left: [
          const MoveTo(Vec2(220, 220)),
          const LineTo(Vec2(780, 220)),
          const LineTo(Vec2(780, 780)),
          const LineTo(Vec2(320, 780)),
          const LineTo(Vec2(320, 340)),
          const LineTo(Vec2(680, 340)),
          const LineTo(Vec2(680, 660)),
          const LineTo(Vec2(420, 660)),
          const LineTo(Vec2(420, 460)),
          const LineTo(Vec2(560, 460)),
        ],
      ),
      _level(
        id: 55, pack: 5, title: 'Trefoil Maze', stars: 5, tolerance: 0.040,
        left: [
          const MoveTo(Vec2(500, 500)),
          const CubicTo(cp1: Vec2(250, 200), cp2: Vec2(400, 150), to: Vec2(500, 200)),
          const CubicTo(cp1: Vec2(600, 150), cp2: Vec2(750, 200), to: Vec2(500, 500)),
          const CubicTo(cp1: Vec2(750, 600), cp2: Vec2(600, 800), to: Vec2(500, 750)),
          const CubicTo(cp1: Vec2(400, 800), cp2: Vec2(250, 600), to: Vec2(500, 500)),
        ],
      ),
      _level(
        id: 56, pack: 5, title: 'Diamond Maze', stars: 5, tolerance: 0.040,
        left: [
          const MoveTo(Vec2(500, 180)),
          const LineTo(Vec2(220, 500)),
          const LineTo(Vec2(500, 820)),
          const LineTo(Vec2(780, 500)),
          const LineTo(Vec2(500, 280)),
          const LineTo(Vec2(320, 500)),
          const LineTo(Vec2(500, 720)),
          const LineTo(Vec2(680, 500)),
          const LineTo(Vec2(500, 400)),
        ],
      ),
      _level(
        id: 57, pack: 5, title: 'Castle Ramparts', stars: 5, tolerance: 0.040,
        left: [
          const MoveTo(Vec2(200, 750)),
          const LineTo(Vec2(200, 400)),
          const LineTo(Vec2(350, 400)),
          const LineTo(Vec2(350, 600)),
          const LineTo(Vec2(500, 600)),
          const LineTo(Vec2(500, 250)),
          const LineTo(Vec2(650, 250)),
          const LineTo(Vec2(650, 500)),
          const LineTo(Vec2(800, 500)),
          const LineTo(Vec2(800, 750)),
        ],
      ),
      _level(
        id: 58, pack: 5, title: 'Dragon Tail', stars: 5, tolerance: 0.040,
        left: [
          const MoveTo(Vec2(200, 300)),
          const LineTo(Vec2(400, 300)),
          const LineTo(Vec2(300, 500)),
          const LineTo(Vec2(500, 500)),
          const CubicTo(cp1: Vec2(750, 500), cp2: Vec2(750, 250), to: Vec2(600, 250)),
          const CubicTo(cp1: Vec2(450, 250), cp2: Vec2(500, 750), to: Vec2(750, 750)),
        ],
      ),
      _level(
        id: 59, pack: 5, title: 'Starburst Track', stars: 5, tolerance: 0.040,
        left: createStar(
          center: const Vec2(500, 500),
          outerRadius: 280,
          innerRadius: 150,
          points: 6,
        ),
      ),
      _level(
        id: 60, pack: 5, title: 'Master Coordinate', stars: 5, tolerance: 0.040,
        left: [
          const MoveTo(Vec2(200, 220)),
          // Section 1: Sweeping Arch
          const CubicTo(cp1: Vec2(400, 180), cp2: Vec2(600, 250), to: Vec2(650, 400)),
          // Section 2: Sharp Mountain Zigzag
          const LineTo(Vec2(350, 400)),
          const LineTo(Vec2(500, 550)),
          const LineTo(Vec2(250, 550)),
          // Section 3: Loop de loop
          const CubicTo(cp1: Vec2(250, 750), cp2: Vec2(650, 750), to: Vec2(650, 600)),
          // Section 4: Spiral center finale
          ...createSpiral(
            center: const Vec2(500, 600),
            startRadius: 150,
            endRadius: 40,
            startAngleRad: 0,
            totalAngleRad: math.pi * 2.0,
            segments: 20,
          ).sublist(1),
        ],
      ),
    ];
  }

  // --- Helper Constructor ---

  static LevelData _level({
    required int id,
    required int pack,
    required String title,
    required int stars,
    required double tolerance,
    required List<PathCommand> left,
    LevelMode mode = LevelMode.mirror,
    int rounds = 3,
  }) {
    return LevelData(
      id: id,
      pack: pack,
      title: title,
      stars: stars,
      mode: mode,
      rounds: rounds,
      tolerance: tolerance,
      leftCommands: left,
    );
  }

  // --- Parametric Shape Generators ---

  /// Helper to create smooth sine waves
  static List<PathCommand> createSineWave({
    required double startX,
    required double startY,
    required double length,
    required double amplitude,
    required int cycles,
  }) {
    final commands = <PathCommand>[MoveTo(Vec2(startX, startY))];
    final double cycleLen = length / cycles;

    for (int i = 0; i < cycles; i++) {
      final double x0 = startX + (i * cycleLen);
      final double x1 = x0 + (cycleLen / 2);
      final double x2 = x0 + cycleLen;

      commands.add(
        CubicTo(
          cp1: Vec2(x0 + cycleLen * 0.15, startY - amplitude),
          cp2: Vec2(x1 - cycleLen * 0.15, startY - amplitude),
          to: Vec2(x1, startY),
        ),
      );
      commands.add(
        CubicTo(
          cp1: Vec2(x1 + cycleLen * 0.15, startY + amplitude),
          cp2: Vec2(x2 - cycleLen * 0.15, startY + amplitude),
          to: Vec2(x2, startY),
        ),
      );
    }
    return commands;
  }

  /// Helper to create circular / elliptic arcs
  static List<PathCommand> createArc({
    required Vec2 center,
    required double radiusX,
    required double radiusY,
    required double startAngleRad,
    required double sweepAngleRad,
    int segments = 12,
  }) {
    final commands = <PathCommand>[];
    final double step = sweepAngleRad / segments;

    final startX = center.x + radiusX * math.cos(startAngleRad);
    final startY = center.y + radiusY * math.sin(startAngleRad);
    commands.add(MoveTo(Vec2(startX, startY)));

    for (int i = 1; i <= segments; i++) {
      final theta = startAngleRad + (i * step);
      final x = center.x + radiusX * math.cos(theta);
      final y = center.y + radiusY * math.sin(theta);
      commands.add(LineTo(Vec2(x, y)));
    }
    return commands;
  }

  /// Helper to create smooth Archimedean spirals
  static List<PathCommand> createSpiral({
    required Vec2 center,
    required double startRadius,
    required double endRadius,
    required double startAngleRad,
    required double totalAngleRad,
    int segments = 32,
  }) {
    final commands = <PathCommand>[];
    for (int i = 0; i <= segments; i++) {
      final t = i / segments;
      final r = startRadius + (endRadius - startRadius) * t;
      final theta = startAngleRad + (totalAngleRad * t);
      final pt = Vec2(center.x + r * math.cos(theta), center.y + r * math.sin(theta));
      if (i == 0) {
        commands.add(MoveTo(pt));
      } else {
        commands.add(LineTo(pt));
      }
    }
    return commands;
  }

  /// Helper to create logarithmic spirals
  static List<PathCommand> createLogSpiral({
    required Vec2 center,
    required double startRadius,
    required double growthRate,
    required double totalAngleRad,
    int segments = 36,
  }) {
    final commands = <PathCommand>[];
    for (int i = 0; i <= segments; i++) {
      final t = i / segments;
      final theta = totalAngleRad * t;
      final r = startRadius * math.exp(growthRate * theta);
      final pt = Vec2(center.x + r * math.cos(theta), center.y + r * math.sin(theta));
      if (i == 0) {
        commands.add(MoveTo(pt));
      } else {
        commands.add(LineTo(pt));
      }
    }
    return commands;
  }

  /// Helper to create vertical figure-8s (Lissajous)
  static List<PathCommand> createFigureEight({
    required Vec2 center,
    required double radiusX,
    required double radiusY,
    int segments = 36,
  }) {
    final commands = <PathCommand>[];
    for (int i = 0; i <= segments; i++) {
      final t = (i / segments) * 2 * math.pi;
      final x = center.x + radiusX * math.sin(t);
      final y = center.y + radiusY * math.sin(t) * math.cos(t);
      final pt = Vec2(x, y);
      if (i == 0) {
        commands.add(MoveTo(pt));
      } else {
        commands.add(LineTo(pt));
      }
    }
    return commands;
  }

  /// Helper to create horizontal infinity lemniscates
  static List<PathCommand> createHorizontalLemniscate({
    required Vec2 center,
    required double radiusX,
    required double radiusY,
    int segments = 36,
  }) {
    final commands = <PathCommand>[];
    for (int i = 0; i <= segments; i++) {
      final t = (i / segments) * 2 * math.pi;
      final x = center.x + radiusX * math.sin(t) * math.cos(t);
      final y = center.y + radiusY * math.sin(t);
      final pt = Vec2(x, y);
      if (i == 0) {
        commands.add(MoveTo(pt));
      } else {
        commands.add(LineTo(pt));
      }
    }
    return commands;
  }

  /// Helper to create multi-pointed stars
  static List<PathCommand> createStar({
    required Vec2 center,
    required double outerRadius,
    required double innerRadius,
    int points = 5,
  }) {
    final commands = <PathCommand>[];
    final totalSteps = points * 2;
    final angleStep = (2 * math.pi) / totalSteps;
    for (int i = 0; i <= totalSteps; i++) {
      final r = (i % 2 == 0) ? outerRadius : innerRadius;
      final theta = -math.pi / 2 + (i * angleStep);
      final pt = Vec2(center.x + r * math.cos(theta), center.y + r * math.sin(theta));
      if (i == 0) {
        commands.add(MoveTo(pt));
      } else {
        commands.add(LineTo(pt));
      }
    }
    return commands;
  }

  /// Helper to create regular polygons (hexagon, etc.)
  static List<PathCommand> createRegularPolygon({
    required Vec2 center,
    required double radius,
    required int sides,
  }) {
    final commands = <PathCommand>[];
    final angleStep = (2 * math.pi) / sides;
    for (int i = 0; i <= sides; i++) {
      final theta = -math.pi / 2 + (i * angleStep);
      final pt = Vec2(center.x + radius * math.cos(theta), center.y + radius * math.sin(theta));
      if (i == 0) {
        commands.add(MoveTo(pt));
      } else {
        commands.add(LineTo(pt));
      }
    }
    return commands;
  }
}
