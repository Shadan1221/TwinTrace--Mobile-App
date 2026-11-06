import 'dart:ui';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../../core/engine/level_model.dart';
import '../../../core/engine/trace_tracker.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/services/haptics_service.dart';
import '../domain/board_projection.dart';
import '../domain/touch_zone.dart';
import 'painters/effects_painter.dart';
import 'painters/guide_painter.dart';
import 'painters/ink_notifier.dart';
import 'painters/ink_painter.dart';

class DualCanvasWidget extends StatefulWidget {
  final InkNotifier inkNotifier;
  final LevelData? level;
  final TolerancePreset tolerancePreset;
  final bool enforceStartDot;
  final Offset? leftStartDot;
  final Offset? leftEndDot;
  final Offset? rightStartDot;
  final Offset? rightEndDot;
  final Path? leftGuidePath;
  final Path? rightGuidePath;
  final HapticsService? hapticsService;
  final AudioService? audioService;
  final void Function(TouchZone zone, double progress, bool onTrack, bool isCompleted)? onProgress;
  final VoidCallback? onBothCompleted;
  final VoidCallback? onEraseCompleted;
  final Function(TouchZone zone, Offset point)? onPointerDownTrack;
  final Function(TouchZone zone, Offset point)? onPointerMoveTrack;
  final Function(TouchZone zone)? onPointerUpTrack;
  final Function(TraceTracker? leftTracker, TraceTracker? rightTracker)? onTrackersUpdated;

  const DualCanvasWidget({
    super.key,
    required this.inkNotifier,
    this.level,
    this.tolerancePreset = TolerancePreset.normal,
    this.enforceStartDot = false,
    this.leftStartDot,
    this.leftEndDot,
    this.rightStartDot,
    this.rightEndDot,
    this.leftGuidePath,
    this.rightGuidePath,
    this.hapticsService,
    this.audioService,
    this.onProgress,
    this.onBothCompleted,
    this.onEraseCompleted,
    this.onPointerDownTrack,
    this.onPointerMoveTrack,
    this.onPointerUpTrack,
    this.onTrackersUpdated,
  });

  @override
  State<DualCanvasWidget> createState() => DualCanvasWidgetState();
}

class DualCanvasWidgetState extends State<DualCanvasWidget> {
  // Pointer tracking
  int? _leftPointerId;
  int? _rightPointerId;
  final Map<int, TouchZone> _pointerToZone = {};

  // Board layout rect in local coordinates
  Rect _boardRect = Rect.zero;
  BoardProjection? _projection;

  // Trackers
  TraceTracker? _leftTracker;
  TraceTracker? _rightTracker;
  bool _leftEndDotReached = false;
  bool _rightEndDotReached = false;
  bool _bothCompletedTriggered = false;

  // Haptic distance accumulators (trigger soft tick every ~40px)
  double _leftTickDistanceAccumulator = 0.0;
  double _rightTickDistanceAccumulator = 0.0;
  Offset? _lastLeftPoint;
  Offset? _lastRightPoint;

  // Computed paths and dots from level
  Path? _computedLeftPath;
  Path? _computedRightPath;
  Offset? _computedLeftStartDot;
  Offset? _computedLeftEndDot;
  Offset? _computedRightStartDot;
  Offset? _computedRightEndDot;

  // Palm rejection maximum radiusMajor
  static const double _palmRejectionRadius = 36.0;

  @override
  void initState() {
    super.initState();
    _initTrackers();
  }

  @override
  void didUpdateWidget(DualCanvasWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.level != oldWidget.level ||
        widget.tolerancePreset != oldWidget.tolerancePreset) {
      _initTrackers();
      _recomputePaths();
    }
  }

  void _initTrackers() {
    if (widget.level != null) {
      final lvl = widget.level!;
      final effectiveTolerance =
          (lvl.tolerance * 1000.0) * widget.tolerancePreset.multiplier;

      _leftTracker = TraceTracker(
        polyline: lvl.leftPolyline,
        startDot: lvl.leftStartDot,
        endDot: lvl.leftEndDot,
        tolerance: effectiveTolerance,
        endDotRadius: 65.0,
        resumeRadius: 90.0,
      );

      _rightTracker = TraceTracker(
        polyline: lvl.rightPolyline,
        startDot: lvl.rightStartDot,
        endDot: lvl.rightEndDot,
        tolerance: effectiveTolerance,
        endDotRadius: 65.0,
        resumeRadius: 90.0,
      );
    } else {
      _leftTracker = null;
      _rightTracker = null;
    }
    _leftEndDotReached = false;
    _rightEndDotReached = false;
    _bothCompletedTriggered = false;
    _leftTickDistanceAccumulator = 0.0;
    _rightTickDistanceAccumulator = 0.0;
    _lastLeftPoint = null;
    _lastRightPoint = null;
    widget.onTrackersUpdated?.call(_leftTracker, _rightTracker);
  }

  void resetTrackers() {
    _leftTracker?.reset();
    _rightTracker?.reset();
    _leftEndDotReached = false;
    _rightEndDotReached = false;
    _bothCompletedTriggered = false;
    _leftTickDistanceAccumulator = 0.0;
    _rightTickDistanceAccumulator = 0.0;
    _lastLeftPoint = null;
    _lastRightPoint = null;
    _leftPointerId = null;
    _rightPointerId = null;
    _pointerToZone.clear();
    widget.inkNotifier.clear();
    widget.onTrackersUpdated?.call(_leftTracker, _rightTracker);
  }

  TraceTracker? get leftTracker => _leftTracker;
  TraceTracker? get rightTracker => _rightTracker;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _computeBoardRect(constraints.biggest);

        final activeLeftPath = _computedLeftPath ?? widget.leftGuidePath;
        final activeRightPath = _computedRightPath ?? widget.rightGuidePath;
        final activeLeftStartDot = _computedLeftStartDot ?? widget.leftStartDot;
        final activeLeftEndDot = _computedLeftEndDot ?? widget.leftEndDot;
        final activeRightStartDot = _computedRightStartDot ?? widget.rightStartDot;
        final activeRightEndDot = _computedRightEndDot ?? widget.rightEndDot;

        return Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: _handlePointerDown,
          onPointerMove: _handlePointerMove,
          onPointerUp: _handlePointerUp,
          onPointerCancel: _handlePointerCancel,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Layer (a): Static Board & Guide Path
              RepaintBoundary(
                child: CustomPaint(
                  size: constraints.biggest,
                  painter: GuidePainter(
                    boardRect: _boardRect,
                    leftGuidePath: activeLeftPath,
                    rightGuidePath: activeRightPath,
                    leftStartDot: activeLeftStartDot,
                    leftEndDot: activeLeftEndDot,
                    rightStartDot: activeRightStartDot,
                    rightEndDot: activeRightEndDot,
                  ),
                ),
              ),

              // Layer (b): Live Ink (Driven strictly by notifier, 0 widget rebuilds)
              RepaintBoundary(
                child: CustomPaint(
                  size: constraints.biggest,
                  painter: InkPainter(notifier: widget.inkNotifier),
                ),
              ),

              // Layer (c): Effects & Cursor Halo
              RepaintBoundary(
                child: CustomPaint(
                  size: constraints.biggest,
                  painter: EffectsPainter(notifier: widget.inkNotifier),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _computeBoardRect(Size size) {
    const double horizontalMargin = 20.0;
    const double verticalMargin = 16.0;

    final availableWidth = size.width - (horizontalMargin * 2);
    final availableHeight = size.height - (verticalMargin * 2);

    // Prefer 2:1 aspect ratio for twin square pads (1000x1000 per half)
    double boardWidth = availableWidth;
    double boardHeight = boardWidth / 2.0;

    if (boardHeight > availableHeight) {
      boardHeight = availableHeight;
      boardWidth = boardHeight * 2.0;
    }

    final left = (size.width - boardWidth) / 2.0;
    final top = (size.height - boardHeight) / 2.0;
    final newRect = Rect.fromLTWH(left, top, boardWidth, boardHeight);

    if (_boardRect != newRect) {
      _boardRect = newRect;
      _projection = BoardProjection(_boardRect);
      _recomputePaths();
    }
  }

  void _recomputePaths() {
    if (_projection == null || widget.level == null) return;
    final lvl = widget.level!;
    _computedLeftPath = _projection!.commandsToFlutterPath(lvl.leftCommands, TouchZone.left);
    _computedRightPath = _projection!.commandsToFlutterPath(lvl.rightCommands, TouchZone.right);
    _computedLeftStartDot = _projection!.virtualToScreen(lvl.leftStartDot, TouchZone.left);
    _computedLeftEndDot = _projection!.virtualToScreen(lvl.leftEndDot, TouchZone.left);
    _computedRightStartDot = _projection!.virtualToScreen(lvl.rightStartDot, TouchZone.right);
    _computedRightEndDot = _projection!.virtualToScreen(lvl.rightEndDot, TouchZone.right);
  }

  bool _isPalm(PointerDownEvent event) {
    if (event.radiusMajor > _palmRejectionRadius) return true;
    if (event.kind == PointerDeviceKind.touch && event.pressure > 1.5) return true;
    return false;
  }

  bool _isValidDevice(PointerDeviceKind kind) {
    return kind == PointerDeviceKind.touch ||
        kind == PointerDeviceKind.stylus ||
        kind == PointerDeviceKind.invertedStylus;
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (!_isValidDevice(event.kind)) return;
    if (_isPalm(event)) return;

    final localPos = event.localPosition;
    if (!_boardRect.contains(localPos)) return;

    final dividerX = _boardRect.center.dx;
    final TouchZone zone = localPos.dx < dividerX ? TouchZone.left : TouchZone.right;

    // Check if zone already has an active drawing pointer
    if (zone.isLeft && _leftPointerId != null) return;
    if (zone.isRight && _rightPointerId != null) return;

    if (widget.inkNotifier.isEraseMode) {
      if (zone.isLeft) {
        _leftPointerId = event.pointer;
        _lastLeftPoint = localPos;
        _leftTickDistanceAccumulator = 0.0;
      } else {
        _rightPointerId = event.pointer;
        _lastRightPoint = localPos;
        _rightTickDistanceAccumulator = 0.0;
      }
      _pointerToZone[event.pointer] = zone;
      final percent = widget.inkNotifier.scrubAt(zone, localPos);
      widget.hapticsService?.play(HapticPattern.eraseTick);
      widget.audioService?.play(SoundEffect.eraseSwish);
      widget.onPointerDownTrack?.call(zone, localPos);
      if (percent >= 0.95) {
        widget.onEraseCompleted?.call();
      }
      return;
    }

    bool onTrack = true;
    final tracker = zone.isLeft ? _leftTracker : _rightTracker;

    if (tracker != null && _projection != null) {
      final virtualPos = _projection!.screenToVirtual(localPos, zone);
      final accepted = tracker.onTouchDown(virtualPos);
      if (widget.enforceStartDot && !accepted) {
        return;
      }
      onTrack = tracker.onTrack;

      if (accepted && tracker.progress < 0.05) {
        // Start dot touch event
        widget.hapticsService?.play(HapticPattern.startDot);
        widget.audioService?.play(SoundEffect.startDotPop);
      }
    } else if (widget.enforceStartDot) {
      final startDot = zone.isLeft
          ? (_computedLeftStartDot ?? widget.leftStartDot)
          : (_computedRightStartDot ?? widget.rightStartDot);
      if (startDot != null) {
        final dist = (localPos - startDot).distance;
        if (dist > 56.0) {
          return;
        }
      }
    }

    // Register active pointer for this zone
    if (zone.isLeft) {
      _leftPointerId = event.pointer;
      _lastLeftPoint = localPos;
      _leftTickDistanceAccumulator = 0.0;
    } else {
      _rightPointerId = event.pointer;
      _lastRightPoint = localPos;
      _rightTickDistanceAccumulator = 0.0;
    }
    _pointerToZone[event.pointer] = zone;

    widget.inkNotifier.startStroke(zone, localPos, onTrack: onTrack);
    widget.onPointerDownTrack?.call(zone, localPos);

    if (tracker != null) {
      widget.onProgress?.call(zone, tracker.progress, tracker.onTrack, tracker.isCompleted);
    }
  }

  void _handlePointerMove(PointerMoveEvent event) {
    final zone = _pointerToZone[event.pointer];
    if (zone == null) return;

    final clampedPos = _clampToZone(event.localPosition, zone);

    if (widget.inkNotifier.isEraseMode) {
      final erasePercent = widget.inkNotifier.scrubAt(zone, clampedPos);
      final lastPoint = zone.isLeft ? _lastLeftPoint : _lastRightPoint;
      if (lastPoint != null) {
        final dist = (clampedPos - lastPoint).distance;
        if (zone.isLeft) {
          _leftTickDistanceAccumulator += dist;
          _lastLeftPoint = clampedPos;
        } else {
          _rightTickDistanceAccumulator += dist;
          _lastRightPoint = clampedPos;
        }
        final acc = zone.isLeft ? _leftTickDistanceAccumulator : _rightTickDistanceAccumulator;
        if (acc >= 25.0) {
          if (zone.isLeft) {
            _leftTickDistanceAccumulator = 0.0;
          } else {
            _rightTickDistanceAccumulator = 0.0;
          }
          widget.hapticsService?.play(HapticPattern.eraseTick);
        }
      }
      if (erasePercent >= 0.95) {
        widget.onEraseCompleted?.call();
      }
      widget.onPointerMoveTrack?.call(zone, clampedPos);
      return;
    }

    bool onTrack = true;
    final tracker = zone.isLeft ? _leftTracker : _rightTracker;

    if (tracker != null && _projection != null) {
      final virtualPos = _projection!.screenToVirtual(clampedPos, zone);
      tracker.onTouchMove(virtualPos);
      onTrack = tracker.onTrack;

      widget.inkNotifier.appendPoint(zone, clampedPos, onTrack: onTrack);
      widget.onProgress?.call(zone, tracker.progress, tracker.onTrack, tracker.isCompleted);

      // Distance and haptic tick dispatching
      final lastPoint = zone.isLeft ? _lastLeftPoint : _lastRightPoint;
      if (lastPoint != null) {
        final distDelta = (clampedPos - lastPoint).distance;
        if (zone.isLeft) {
          _leftTickDistanceAccumulator += distDelta;
          _lastLeftPoint = clampedPos;
        } else {
          _rightTickDistanceAccumulator += distDelta;
          _lastRightPoint = clampedPos;
        }

        final acc = zone.isLeft ? _leftTickDistanceAccumulator : _rightTickDistanceAccumulator;
        if (acc >= 40.0) {
          if (zone.isLeft) {
            _leftTickDistanceAccumulator = 0.0;
          } else {
            _rightTickDistanceAccumulator = 0.0;
          }

          if (onTrack) {
            final inSync = (_leftTracker != null && _rightTracker != null) &&
                (_leftTracker!.progress - _rightTracker!.progress).abs() < 0.05 &&
                widget.inkNotifier.isLeftActive &&
                widget.inkNotifier.isRightActive;

            widget.hapticsService?.play(
              inSync ? HapticPattern.inSyncHum : HapticPattern.progressTick,
            );
          } else {
            widget.hapticsService?.play(HapticPattern.offTrack);
          }
        }
      }

      // Reaching end dot tick
      if (tracker.isCompleted) {
        if (zone.isLeft && !_leftEndDotReached) {
          _leftEndDotReached = true;
          widget.hapticsService?.play(HapticPattern.endDot);
        } else if (zone.isRight && !_rightEndDotReached) {
          _rightEndDotReached = true;
          widget.hapticsService?.play(HapticPattern.endDot);
        }
      }

      // Check simultaneous completion
      if (!_bothCompletedTriggered &&
          _leftTracker?.isCompleted == true &&
          _rightTracker?.isCompleted == true) {
        _bothCompletedTriggered = true;
        widget.hapticsService?.play(HapticPattern.celebration);
        widget.audioService?.play(SoundEffect.completionChime);
        widget.onBothCompleted?.call();
      }
    } else {
      widget.inkNotifier.appendPoint(zone, clampedPos, onTrack: onTrack);
    }

    widget.onPointerMoveTrack?.call(zone, clampedPos);
  }

  void _handlePointerUp(PointerUpEvent event) {
    _cleanupPointer(event.pointer);
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    _cleanupPointer(event.pointer);
  }

  void _cleanupPointer(int pointerId) {
    final zone = _pointerToZone.remove(pointerId);
    if (zone != null) {
      if (zone.isLeft && _leftPointerId == pointerId) {
        _leftPointerId = null;
        _leftTracker?.onTouchUp();
        _lastLeftPoint = null;
      } else if (zone.isRight && _rightPointerId == pointerId) {
        _rightPointerId = null;
        _rightTracker?.onTouchUp();
        _lastRightPoint = null;
      }
      widget.inkNotifier.endStroke(zone);
      widget.onPointerUpTrack?.call(zone);
    }
  }

  Offset _clampToZone(Offset point, TouchZone zone) {
    final double left = zone.isLeft ? _boardRect.left : _boardRect.center.dx;
    final double right = zone.isLeft ? _boardRect.center.dx : _boardRect.right;
    final double top = _boardRect.top;
    final double bottom = _boardRect.bottom;

    return Offset(
      point.dx.clamp(left, right),
      point.dy.clamp(top, bottom),
    );
  }
}
