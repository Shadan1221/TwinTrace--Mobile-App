import 'package:flutter/material.dart';
import '../../domain/touch_zone.dart';

class InkPoint {
  final Offset position;
  final bool onTrack;

  const InkPoint(this.position, {this.onTrack = true});
}

class InkNotifier extends ChangeNotifier {
  final List<List<InkPoint>> _leftStrokes = [];
  final List<List<InkPoint>> _rightStrokes = [];

  List<List<InkPoint>> get leftStrokes => _leftStrokes;
  List<List<InkPoint>> get rightStrokes => _rightStrokes;

  Offset? _leftCursor;
  Offset? _rightCursor;

  Offset? get leftCursor => _leftCursor;
  Offset? get rightCursor => _rightCursor;

  bool _leftActive = false;
  bool _rightActive = false;

  bool get isLeftActive => _leftActive;
  bool get isRightActive => _rightActive;

  // Erase Mode State
  bool _isEraseMode = false;
  int _initialPointCount = 0;
  int _erasedPointCount = 0;

  bool get isEraseMode => _isEraseMode;
  double get eraseProgress =>
      _initialPointCount > 0 ? (_erasedPointCount / _initialPointCount).clamp(0.0, 1.0) : 0.0;

  void startEraseMode() {
    _isEraseMode = true;
    _initialPointCount = _countTotalPoints();
    if (_initialPointCount == 0) _initialPointCount = 1;
    _erasedPointCount = 0;
    notifyListeners();
  }

  void endEraseMode() {
    _isEraseMode = false;
    clear();
  }

  int _countTotalPoints() {
    int count = 0;
    for (final s in _leftStrokes) {
      count += s.length;
    }
    for (final s in _rightStrokes) {
      count += s.length;
    }
    return count;
  }

  /// Scrubs ink within eraserRadius from position. Returns percentage erased [0.0..1.0].
  double scrubAt(TouchZone zone, Offset position, {double eraserRadius = 44.0}) {
    if (zone.isLeft) {
      _leftCursor = position;
      _leftActive = true;
    } else {
      _rightCursor = position;
      _rightActive = true;
    }

    _scrubStrokeList(_leftStrokes, position, eraserRadius);
    _scrubStrokeList(_rightStrokes, position, eraserRadius);

    final currentTotal = _countTotalPoints();
    _erasedPointCount = (_initialPointCount - currentTotal).clamp(0, _initialPointCount);

    notifyListeners();
    return eraseProgress;
  }

  void _scrubStrokeList(List<List<InkPoint>> strokes, Offset center, double radius) {
    final double radiusSquared = radius * radius;
    for (int i = 0; i < strokes.length; i++) {
      final stroke = strokes[i];
      stroke.removeWhere((pt) => (pt.position - center).distanceSquared <= radiusSquared);
    }
    strokes.removeWhere((stroke) => stroke.isEmpty);
  }

  void startStroke(TouchZone zone, Offset point, {bool onTrack = true}) {
    if (_isEraseMode) {
      scrubAt(zone, point);
      return;
    }

    if (zone.isLeft) {
      _leftStrokes.add([InkPoint(point, onTrack: onTrack)]);
      _leftCursor = point;
      _leftActive = true;
    } else {
      _rightStrokes.add([InkPoint(point, onTrack: onTrack)]);
      _rightCursor = point;
      _rightActive = true;
    }
    notifyListeners();
  }

  void appendPoint(TouchZone zone, Offset point, {bool onTrack = true}) {
    if (_isEraseMode) {
      scrubAt(zone, point);
      return;
    }

    if (zone.isLeft) {
      if (_leftStrokes.isEmpty) {
        _leftStrokes.add([InkPoint(point, onTrack: onTrack)]);
      } else {
        _leftStrokes.last.add(InkPoint(point, onTrack: onTrack));
      }
      _leftCursor = point;
    } else {
      if (_rightStrokes.isEmpty) {
        _rightStrokes.add([InkPoint(point, onTrack: onTrack)]);
      } else {
        _rightStrokes.last.add(InkPoint(point, onTrack: onTrack));
      }
      _rightCursor = point;
    }
    notifyListeners();
  }

  void endStroke(TouchZone zone) {
    if (zone.isLeft) {
      _leftActive = false;
      _leftCursor = null;
    } else {
      _rightActive = false;
      _rightCursor = null;
    }
    notifyListeners();
  }

  void clear() {
    _leftStrokes.clear();
    _rightStrokes.clear();
    _leftCursor = null;
    _rightCursor = null;
    _leftActive = false;
    _rightActive = false;
    _isEraseMode = false;
    _initialPointCount = 0;
    _erasedPointCount = 0;
    notifyListeners();
  }
}
