# Google Play Store Listing & Launch Checklist

This document contains all production metadata, copy, graphic asset requirements, and deployment instructions for publishing **TwinTrace: Mirror Draw** to Google Play.

---

## 1. App Listing Metadata

### App Title (max 30 characters)
`TwinTrace: Mirror Draw for Kids`
*(Length: 30 characters)*

### Short Description (max 80 characters)
`Dual-hand mirror drawing activity to boost focus, coordination & brain agility!`
*(Length: 79 characters)*

### Full Description (max 4000 characters)
```text
TwinTrace: Mirror Draw is the ultimate bilateral coordination and brain-training activity for kids aged 3 to 7! Inspired by physical dry-erase dual-drawing boards, TwinTrace transforms screen time into an active, tactile motor-skill workout.

Held horizontally in landscape, the screen splits into two side-by-side drawing pads. The left hand guides a blue marker while the right hand guides a red marker. Both paths mirror each other horizontally in real-time. By tracing both sides simultaneously with two fingers or styluses, children build strong connections between both hemispheres of the brain!

🌟 WHY PARENTS & EDUCATORS LOVE TWINTRACE:
• Bilateral Coordination: Exercises both left and right brain hemispheres simultaneously.
• Left/Right Spatial Discrimination: Helps young minds master mirror symmetry and spatial orientation.
• Focus & Fine Motor Agility: Teaches steady hand-eye control, finger deceleration, and two-hand synchronization.
• Multi-Touch Whiteboard Magic: Once both paths are traced, kids use both hands to scrub the ink away with interactive sponges and sparkling bubble effects!
• Gentle, Positive Reinforcement: Designed with Ollie the Owl mascot, warm pastel boards, celebratory chimes, and star badges (every child earns at least 1 star to encourage perseverance).

🎮 60 EXCITING LEVELS ACROSS 5 THEMED PACKS:
1. 💧 Gentle Waters (Levels 1–12): Calming arches, domes, flowing waves, and gentle water droplets.
2. ⛰️ Mountain Climbers (Levels 13–24): Sharp peaks, zigzag ridges, switchback trails, and giant staircases.
3. 🌿 Meadow Loops (Levels 25–36): Playful loop-de-loops, figure-8s, butterfly wings, hearts, and flower petals.
4. ✨ Cosmic Spirals (Levels 37–48): Inward vortexes, galactic coils, planet rings, and expanding supernovas.
5. 🧩 Wonder Mazes (Levels 49–60): Geometric stars, labyrinths, meanders, and the Master Coordinate finale!

🛡️ 100% KID-SAFE & DESIGNED FOR FAMILIES:
• Zero Ads: No banner ads, no popups, no video interruptions.
• Zero In-App Purchases: Complete access to all 60 levels with no hidden fees or subscriptions.
• 100% Offline: Operates with no internet permission required. No user data is ever collected or transmitted.
• Protected Parents Zone: Locked behind an arithmetic gate. Customize tracing tolerance (Easy / Normal / Hard), vibration intensity, sound effects, view learning trends, or unlock all levels for free play.
• High-Precision Multi-Touch: Uses raw pointer isolation to prevent gesture conflict and palm interference.

Give your child the gift of bilateral focus, fine motor control, and creative confidence with TwinTrace!
```

---

## 2. Graphic Asset Requirements

| Asset | Specifications | Format | Purpose |
|---|---|---|---|
| **App Icon** | 512 x 512 px, 32-bit PNG with alpha | PNG | Google Play store icon |
| **Feature Graphic** | 1024 x 500 px, 24-bit PNG/JPEG, no alpha | JPEG / PNG | Store listing banner (TwinTrace mascot & dual paths) |
| **Phone Screenshots** | Min 2, max 8 screenshots in 16:9 / 18:9 Landscape (e.g. 1920x1080 or 2400x1080) | PNG / JPEG | Showing: (1) Dual tracing, (2) Whiteboard erasing, (3) 60-Level map, (4) Result screen |
| **7-inch Tablet Screenshots** | 1920 x 1200 Landscape | PNG / JPEG | Google Play tablet requirement |
| **10-inch Tablet Screenshots** | 2560 x 1600 Landscape | PNG / JPEG | Google Play large tablet requirement |

---

## 3. Google Play Store Console Setup Steps

1. **Create App:**
   - App Name: `TwinTrace: Mirror Draw for Kids`
   - Default Language: English (United States)
   - App or Game: Game (Educational / Puzzle)
   - Free or Paid: Free
2. **App Content & Declarations:**
   - **Target Audience:** Select `5 and under` and `6 to 8` (Participate in Designed for Families).
   - **Ads:** Select `No, my app does not contain ads`.
   - **Data Safety:** Complete questionnaire as documented in `docs/data_safety_answers.md` (all questions answered "No").
   - **Government Apps / Financial Features:** Not applicable.
   - **Privacy Policy:** Provide URL pointing to the published `docs/privacy_policy.md` (e.g. hosted on GitHub Pages or custom domain).
3. **App Releases:**
   - In **Production** (or **Closed Testing**), upload the Android App Bundle (`.aab`) created via:
     ```bash
     flutter build appbundle --release
     ```

---

## 4. Release Keystore Signing Instructions

To sign the release bundle for Google Play:

1. Generate your release keystore (if you haven't already):
   ```bash
   keytool -genkey -v -keystore android/app/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Copy `android/key.properties.example` to `android/key.properties` and fill in your passwords and file path:
   ```properties
   storePassword=<your-store-password>
   keyPassword=<your-key-password>
   keyAlias=upload
   storeFile=upload-keystore.jks
   ```
3. Run the release build:
   ```bash
   flutter build appbundle --release
   ```
   The generated bundle will be located at:
   `build/app/outputs/bundle/release/app-release.aab`

