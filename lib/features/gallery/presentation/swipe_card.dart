import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../domain/swipe_action.dart';

/// Builds what is drawn over the card while it is dragged: [action] is the
/// direction the drag currently leans toward, [progress] how far toward the
/// commit threshold it has travelled (0..1, reaching 1 at the threshold).
typedef SwipeOverlayBuilder = Widget Function(
    BuildContext context, SwipeAction? action, double progress);

class SwipeCard extends StatefulWidget {
  final Widget child;
  final ValueChanged<SwipeAction> onSwiped;
  final double threshold;
  final SwipeOverlayBuilder? overlayBuilder;

  const SwipeCard({
    super.key,
    required this.child,
    required this.onSwiped,
    this.threshold = 120,
    this.overlayBuilder,
  });

  @override
  State<SwipeCard> createState() => SwipeCardState();
}

class SwipeCardState extends State<SwipeCard> with SingleTickerProviderStateMixin {
  Offset _drag = Offset.zero;
  late final AnimationController _anim;
  Animation<Offset>? _flight;
  SwipeAction? _committing;
  bool _armed = false;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this)
      ..addListener(() {
        final f = _flight;
        if (f != null) setState(() => _drag = f.value);
      });
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  bool get _reduceMotion => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  SwipeAction? _leaning(Offset d) {
    if (d == Offset.zero) return null;
    if (d.dx.abs() >= d.dy.abs()) {
      return d.dx < 0 ? SwipeAction.delete : SwipeAction.keep;
    }
    return d.dy < 0 ? SwipeAction.favourite : SwipeAction.skip;
  }

  double _progress(Offset d) =>
      (math.max(d.dx.abs(), d.dy.abs()) / widget.threshold).clamp(0.0, 1.0);

  void _onPanUpdate(DragUpdateDetails details) {
    if (_committing != null) return;
    _anim.stop();
    setState(() => _drag += details.delta);
    final armed = _progress(_drag) >= 1;
    if (armed && !_armed) HapticFeedback.selectionClick();
    _armed = armed;
  }

  void _onPanEnd(DragEndDetails details) {
    if (_committing != null) return;
    final action = _progress(_drag) >= 1 ? _leaning(_drag) : null;
    _armed = false;
    if (action != null) {
      fling(action);
    } else {
      _animateTo(Offset.zero, const Duration(milliseconds: 260), Curves.easeOutBack);
    }
  }

  /// Draws the full mark for [action], throws the card off in that
  /// direction, then reports the swipe. Buttons call this so a tap reads
  /// the same as a gesture.
  Future<void> fling(SwipeAction action) async {
    if (_committing != null) return;
    _committing = action;
    action == SwipeAction.delete ? HapticFeedback.mediumImpact() : HapticFeedback.lightImpact();

    if (!_reduceMotion) {
      final size = context.size ?? const Size(360, 480);
      final dir = switch (action) {
        SwipeAction.delete => const Offset(-1, 0),
        SwipeAction.keep => const Offset(1, 0),
        SwipeAction.favourite => const Offset(0, -1),
        SwipeAction.skip => const Offset(0, 1),
      };
      // Settle the mark fully drawn at the threshold first, then throw.
      final markPoint = Offset(dir.dx * widget.threshold, dir.dy * widget.threshold);
      if (_progress(_drag) < 1) {
        await _animateTo(markPoint, const Duration(milliseconds: 220), Curves.easeOutCubic);
      }
      final away = Offset(dir.dx * size.width * 1.5, dir.dy * size.height * 1.3);
      await _animateTo(away, const Duration(milliseconds: 200), Curves.easeInCubic);
    }
    if (!mounted) return;
    widget.onSwiped(action);
    // The parent normally replaces this card; if it doesn't, come back.
    if (mounted) {
      setState(() {
        _drag = Offset.zero;
        _committing = null;
      });
    }
  }

  Future<void> _animateTo(Offset target, Duration duration, Curve curve) {
    _flight = Tween<Offset>(begin: _drag, end: target)
        .animate(CurvedAnimation(parent: _anim, curve: curve));
    _anim.duration = _reduceMotion ? Duration.zero : duration;
    return _anim.forward(from: 0).orCancel.catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    final rotation = (_drag.dx / 900).clamp(-0.18, 0.18);
    final action = _committing ?? _leaning(_drag);
    final progress = _committing != null ? 1.0 : _progress(_drag);
    return GestureDetector(
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: Transform.translate(
        offset: _drag,
        child: Transform.rotate(
          angle: rotation,
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              widget.child,
              if (widget.overlayBuilder != null)
                Positioned.fill(
                  child: IgnorePointer(child: widget.overlayBuilder!(context, action, progress)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
