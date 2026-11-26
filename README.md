# TwinTrace: Dual-Hand Mirror Drawing Mobile App 🦉🎨

[![Flutter](https://img.shields.io/badge/Flutter-3.47+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.13+-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-3DDC84?logo=android&logoColor=white)](https://android.com)
[![License](https://img.shields.io/badge/License-MIT-purple.svg)](LICENSE)
[![Google Play Families](https://img.shields.io/badge/Google%20Play-Designed%20for%20Families-green)](https://play.google.com/about/families/)

**TwinTrace: Mirror Draw** is a high-performance bilateral coordination and brain-training mobile game for kids aged 3–7, inspired by physical dry-erase dual-hand activity books. 

Held in **Landscape Mode**, the screen splits into two side-by-side drawing boards. The child traces a blue path on the left and a red horizontally-mirrored path on the right **simultaneously** using two fingers or styluses. Once completed, kids scrub the ink away with interactive sponge erasers and bubbles!

---

## 🌟 Key Features

- **Bilateral Coordination & Focus Training:** Exercises both left and right brain hemispheres simultaneously through symmetric motor tracing.
- **Multi-Touch Isolation Engine:** Built with raw `Listener` pointer dispatching (`pointerId -> zone` map) rather than Flutter's gesture arena, eliminating multi-finger conflicts and allowing independent hand recovery.
- **60 FPS Custom Canvas Pipeline:** 3-layer `RepaintBoundary` rendering architecture (`GuidePainter`, `InkPainter`, `EffectsPainter`) driven by `ChangeNotifier` — zero widget tree rebuilds during rapid drawing.
- **Pure-Dart Math & Path Engine:** Arc-length parameterized polyline flattening (`PathSampler`), real-time orthogonal projection, and monotonic progress tracking with 50+ unit tests and 0 framework dependencies.
- **Interactive Whiteboard Erase Mechanic:** After both hands reach the end dot, children scrub off the ink with responsive sponge graphics and particle effects ($\ge 95\%$ auto-clearing or quick-erase).
- **High-Fidelity Android Haptics:** Custom Kotlin `MethodChannel` plugin supporting API 30+ `VibrationEffect.Composition` primitives (`TICK`, `CLICK`, `LOW_TICK`, `THUD`), API 26+ amplitude waveforms, and global rate limiters (30ms pulse, 250ms off-track buzz).
- **Offline & Kid-Safe by Design:** Zero external telemetry, zero internet permission required (`android.permission.INTERNET` omitted in release manifest), no ads, and full COPPA & Google Play Families compliance.
- **Protected Parents Zone:** Shielded behind an arithmetic parental gate ($X + Y = ?$) for adjusting tracing tolerance (Easy / Normal / Hard), vibration intensity, and viewing learning analytics.

---

## 🎮 60 Levels Across 5 Themed Packs

| Pack | Theme | Levels | Description |
|---|---|---|---|
| **Pack 1** | 💧 Gentle Waters | 1–12 | Arches, gentle domes, soft slopes, ocean waves, water droplets |
| **Pack 2** | ⛰️ Mountain Climbers | 13–24 | Zigzags, sharp mountain peaks, 4-step staircases, castle battlements |
| **Pack 3** | 🌿 Meadow Loops | 25–36 | Single loops, Lissajous figure-eights, infinity knots, clover petals, hearts |
| **Pack 4** | ✨ Cosmic Spirals | 37–48 | Archimedean spirals, S-spirals, nautilus curves, planet rings |
| **Pack 5** | 🧩 Wonder Mazes | 49–60 | Geometric stars, labyrinths, key meanders, Greek keys, Master Coordinate |

> 🛠️ **Level Gallery:** Includes a built-in debug gallery in the Parents Zone to preview, letterbox, and playtest all 60 shapes directly.

---

## 🏗️ Technical Architecture

```
lib/
├── core/
│   ├── engine/                # Pure-Dart Path Engine (0 Flutter imports, 100% testable)
│   │   ├── geometry.dart       # Vec2 math, dot/cross products, bounding boxes
│   │   ├── path_command.dart   # MoveTo, LineTo, QuadTo, CubicTo with mirroring
│   │   ├── path_sampler.dart   # Arc-length parameterization & polyline subdivision
│   │   ├── trace_tracker.dart  # Monotonic forward projection & recovery radius
│   │   ├── scoring_engine.dart # Accuracy & two-hand sync calculation (1-3 stars)
│   │   └── level_model.dart    # Level definition data structures
│   ├── services/              # Audio & Haptics service interfaces
│   │   ├── haptics_service.dart
│   │   └── audio_service.dart
│   ├── storage/               # SharedPreferences & In-Memory storage backends
│   │   └── game_storage.dart
│   └── providers/             # Riverpod state notifiers
├── features/
│   ├── splash/                # Splash screen with mascot
│   ├── home/                  # Main menu (Play, Levels, Parents)
│   ├── levels/                # 5-pack selector grid & Debug Preview gallery
│   ├── game/                  # Dual-canvas interactive tracing & erasing
│   │   ├── presentation/
│   │   │   ├── dual_canvas_widget.dart
│   │   │   ├── game_screen.dart
│   │   │   └── painters/      # Guide, Ink, and Effects CustomPainters
│   │   └── domain/            # TouchZone & BoardProjection (1000x1000 letterboxing)
│   └── parents/               # Settings, progress trends, math parental gate
└── shared/theme/              # Kid-friendly color palette & typography
```

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (v3.24+ recommended)
- [Android SDK](https://developer.android.com/) (API level 34+)
- Physical Android phone or tablet (recommended for multi-touch testing)

### Installation & Run

1. **Clone the repository:**
   ```bash
   git clone https://github.com/Shadan1221/Dual-Hand-Mirror-Drawing-Mobile-App.git
   cd Dual-Hand-Mirror-Drawing-Mobile-App
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run tests:**
   ```bash
   flutter test
   ```

4. **Launch the application:**
   ```bash
   flutter run
   ```

### Building Release Artifacts

- **Android App Bundle (Google Play):**
  ```bash
  flutter build appbundle --release
  ```
- **Android Standalone APK:**
  ```bash
  flutter build apk --release
  ```

---

## 🛡️ Privacy & Compliance

- **COPPA & Google Play Families Certified:** 100% offline with zero user data collection.
- See [docs/privacy_policy.md](docs/privacy_policy.md) for the complete legal declaration.
- See [docs/data_safety_answers.md](docs/data_safety_answers.md) for Google Play Console Data Safety questionnaire answers.

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
