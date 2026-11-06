import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../engine/level_model.dart';
import '../services/haptics_service.dart';

class LevelProgress {
  final int levelId;
  final int stars;
  final int accuracyPercentage;
  final int syncPercentage;

  const LevelProgress({
    required this.levelId,
    required this.stars,
    required this.accuracyPercentage,
    required this.syncPercentage,
  });

  Map<String, dynamic> toJson() => {
        'levelId': levelId,
        'stars': stars,
        'accuracy': accuracyPercentage,
        'sync': syncPercentage,
      };

  factory LevelProgress.fromJson(Map<String, dynamic> json) => LevelProgress(
        levelId: json['levelId'] as int,
        stars: json['stars'] as int,
        accuracyPercentage: json['accuracy'] as int? ?? 100,
        syncPercentage: json['sync'] as int? ?? 100,
      );
}

abstract class StorageBackend {
  int? getInt(String key);
  Future<bool> setInt(String key, int value);
  bool? getBool(String key);
  Future<bool> setBool(String key, bool value);
  String? getString(String key);
  Future<bool> setString(String key, String value);
  Future<bool> remove(String key);
}

class SharedPreferencesBackend implements StorageBackend {
  final SharedPreferences _prefs;
  const SharedPreferencesBackend(this._prefs);

  @override
  int? getInt(String key) => _prefs.getInt(key);
  @override
  Future<bool> setInt(String key, int value) => _prefs.setInt(key, value);
  @override
  bool? getBool(String key) => _prefs.getBool(key);
  @override
  Future<bool> setBool(String key, bool value) => _prefs.setBool(key, value);
  @override
  String? getString(String key) => _prefs.getString(key);
  @override
  Future<bool> setString(String key, String value) => _prefs.setString(key, value);
  @override
  Future<bool> remove(String key) => _prefs.remove(key);
}

class InMemoryBackend implements StorageBackend {
  final Map<String, Object> _store = {};

  @override
  int? getInt(String key) => _store[key] as int?;
  @override
  Future<bool> setInt(String key, int value) async {
    _store[key] = value;
    return true;
  }
  @override
  bool? getBool(String key) => _store[key] as bool?;
  @override
  Future<bool> setBool(String key, bool value) async {
    _store[key] = value;
    return true;
  }
  @override
  String? getString(String key) => _store[key] as String?;
  @override
  Future<bool> setString(String key, String value) async {
    _store[key] = value;
    return true;
  }
  @override
  Future<bool> remove(String key) async {
    _store.remove(key);
    return true;
  }
}

class GameStorage {
  static const String _keyStarsPrefix = 'tt_level_stars_';
  static const String _keyProgressMap = 'tt_progress_map';
  static const String _keyTolerance = 'tt_tolerance_preset';
  static const String _keySoundMuted = 'tt_sound_muted';
  static const String _keyHapticsEnabled = 'tt_haptics_enabled';
  static const String _keyHapticsIntensity = 'tt_haptics_intensity';
  static const String _keyTutorialSeen = 'tt_tutorial_seen';
  static const String _keyAllUnlocked = 'tt_all_unlocked';

  final StorageBackend _backend;

  GameStorage(this._backend);

  factory GameStorage.inMemory() => GameStorage(InMemoryBackend());

  static Future<GameStorage> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return GameStorage(SharedPreferencesBackend(prefs));
    } catch (_) {
      return GameStorage.inMemory();
    }
  }

  // Level progress
  Future<void> saveLevelProgress(LevelProgress progress) async {
    final currentStars = getStarsForLevel(progress.levelId);
    if (progress.stars > currentStars) {
      await _backend.setInt('$_keyStarsPrefix${progress.levelId}', progress.stars);
    }

    final map = _getProgressMap();
    map[progress.levelId.toString()] = progress.toJson();
    await _backend.setString(_keyProgressMap, jsonEncode(map));
  }

  int getStarsForLevel(int levelId) {
    return _backend.getInt('$_keyStarsPrefix$levelId') ?? 0;
  }

  int getTotalStars() {
    int total = 0;
    for (int i = 1; i <= 60; i++) {
      total += getStarsForLevel(i);
    }
    return total;
  }

  int getTotalStarsForPack(int pack) {
    int total = 0;
    final start = (pack - 1) * 12 + 1;
    final end = pack * 12;
    for (int i = start; i <= end; i++) {
      total += getStarsForLevel(i);
    }
    return total;
  }

  bool isPackUnlocked(int pack) {
    if (pack == 1 || isAllUnlocked()) return true;
    final prevPackStars = getTotalStarsForPack(pack - 1);
    return prevPackStars >= 24;
  }

  bool isLevelUnlocked(int levelId) {
    if (levelId == 1 || isAllUnlocked()) return true;
    final pack = ((levelId - 1) ~/ 12) + 1;
    if (!isPackUnlocked(pack)) return false;

    final prevLevelStars = getStarsForLevel(levelId - 1);
    return prevLevelStars >= 1;
  }

  bool isAllUnlocked() {
    return _backend.getBool(_keyAllUnlocked) ?? false;
  }

  Future<void> setAllUnlocked(bool unlocked) async {
    await _backend.setBool(_keyAllUnlocked, unlocked);
  }

  Map<String, dynamic> _getProgressMap() {
    final raw = _backend.getString(_keyProgressMap);
    if (raw == null) return {};
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  List<LevelProgress> getAllProgressHistory() {
    final map = _getProgressMap();
    return map.values
        .map((item) => LevelProgress.fromJson(item as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.levelId.compareTo(b.levelId));
  }

  // Preferences
  TolerancePreset getTolerancePreset() {
    final val = _backend.getString(_keyTolerance);
    return switch (val) {
      'easy' => TolerancePreset.easy,
      'hard' => TolerancePreset.hard,
      _ => TolerancePreset.normal,
    };
  }

  Future<void> setTolerancePreset(TolerancePreset preset) async {
    await _backend.setString(_keyTolerance, preset.name);
  }

  bool getSoundMuted() => _backend.getBool(_keySoundMuted) ?? false;
  Future<void> setSoundMuted(bool muted) async => _backend.setBool(_keySoundMuted, muted);

  bool getHapticsEnabled() => _backend.getBool(_keyHapticsEnabled) ?? true;
  Future<void> setHapticsEnabled(bool enabled) async =>
      _backend.setBool(_keyHapticsEnabled, enabled);

  HapticIntensity getHapticsIntensity() {
    final val = _backend.getString(_keyHapticsIntensity);
    return switch (val) {
      'low' => HapticIntensity.low,
      'high' => HapticIntensity.high,
      _ => HapticIntensity.medium,
    };
  }

  Future<void> setHapticsIntensity(HapticIntensity intensity) async =>
      _backend.setString(_keyHapticsIntensity, intensity.id);

  bool getTutorialSeen() => _backend.getBool(_keyTutorialSeen) ?? false;
  Future<void> setTutorialSeen(bool seen) async => _backend.setBool(_keyTutorialSeen, seen);

  Future<void> resetAllProgress() async {
    for (int i = 1; i <= 60; i++) {
      await _backend.remove('$_keyStarsPrefix$i');
    }
    await _backend.remove(_keyProgressMap);
    await _backend.remove(_keyAllUnlocked);
  }
}
