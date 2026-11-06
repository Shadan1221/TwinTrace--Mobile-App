import 'geometry.dart';

class TraceTracker {
  final ArcLengthPolyline polyline;
  final Vec2 startDot;
  final Vec2 endDot;
  final double tolerance; // In normalized canvas units (e.g. 45.0 for 1000x1000)
  final double endDotRadius; // Generous finish threshold (e.g. 60.0 units)
  final double resumeRadius; // Generous recovery threshold (e.g. 80.0 units)

  TraceTracker({
    required this.polyline,
    required this.startDot,
    required this.endDot,
    this.tolerance = 45.0,
    this.endDotRadius = 60.0,
    this.resumeRadius = 80.0,
  });

  double _progress = 0.0;
  bool _onTrack = true;
  double _distanceFromPath = 0.0;
  bool _isCompleted = false;

  int _totalSamples = 0;
  int _onTrackSamples = 0;

  Vec2? _lastValidPoint;
  bool _isTracing = false;

  // Public getters
  double get progress => _progress;
  bool get onTrack => _onTrack;
  double get distanceFromPath => _distanceFromPath;
  bool get isCompleted => _isCompleted;
  int get totalSamples => _totalSamples;
  int get onTrackSamples => _onTrackSamples;
  double get accuracy =>
      _totalSamples > 0 ? (_onTrackSamples / _totalSamples).clamp(0.0, 1.0) : 1.0;
  Vec2? get lastValidPoint => _lastValidPoint;
  bool get isTracing => _isTracing;

  /// Call when a touch begins in this half
  bool onTouchDown(Vec2 point) {
    _totalSamples++;

    // Case 1: Fresh start at start dot
    if (_progress < 0.05) {
      final distToStart = point.distanceTo(startDot);
      if (distToStart <= (tolerance * 1.5)) {
        _isTracing = true;
        _lastValidPoint = point;
        _onTrack = true;
        _onTrackSamples++;
        return true;
      }
    }

    // Case 2: Resume mid-path from last valid point
    if (_lastValidPoint != null) {
      final distToResume = point.distanceTo(_lastValidPoint!);
      if (distToResume <= resumeRadius) {
        _isTracing = true;
        _onTrack = true;
        _onTrackSamples++;
        return true;
      }
    }

    // Finger started away from start / last valid point
    _onTrack = false;
    return false;
  }

  /// Call on pointer move events
  void onTouchMove(Vec2 point) {
    if (!_isTracing && _progress < 0.05) {
      // Check if finger entered start dot area
      if (point.distanceTo(startDot) <= tolerance) {
        _isTracing = true;
      } else {
        return;
      }
    }

    _totalSamples++;

    // Project point forward from current progress
    final proj = polyline.project(point, minT: _progress, maxWindow: 0.30);
    _distanceFromPath = proj.distance;

    if (proj.distance <= tolerance) {
      _onTrack = true;
      _onTrackSamples++;
      _lastValidPoint = proj.closestPoint;

      // Enforce strictly monotonic forward progress
      if (proj.t > _progress) {
        _progress = proj.t;
      }

      // Check level completion
      if (_progress >= 0.97) {
        final distToEnd = point.distanceTo(endDot);
        if (distToEnd <= endDotRadius) {
          _progress = 1.0;
          _isCompleted = true;
        }
      }
    } else {
      _onTrack = false;
    }
  }

  /// Call when finger lifts
  void onTouchUp() {
    _isTracing = false;
  }

  void reset() {
    _progress = 0.0;
    _onTrack = true;
    _distanceFromPath = 0.0;
    _isCompleted = false;
    _totalSamples = 0;
    _onTrackSamples = 0;
    _lastValidPoint = null;
    _isTracing = false;
  }
}

