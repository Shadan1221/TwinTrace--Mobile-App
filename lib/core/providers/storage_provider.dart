import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../storage/game_storage.dart';

final storageProvider = Provider<GameStorage>((ref) {
  return GameStorage.inMemory();
});
