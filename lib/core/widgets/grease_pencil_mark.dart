import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../../features/gallery/domain/swipe_action.dart';

/// The marks a photographer makes on a contact sheet with a china marker.
///
/// [progress] runs 0..1 and draws the stroke along its length, so a mark can
/// be dragged into existence. Strokes are slightly irregular on purpose: they
/// are drawn by a hand, not a vector tool.
class GreasePencilMark extends StatelessWidget {
  final SwipeAction kind;
  final double progress;
  final double size;
  final double? strokeWidth;
  final Color? color;

  const GreasePencilMark({
    super.key,
    required this.kind,
    this.progress = 1,
    this.size = 120,
    this.strokeWidth,
    this.color,
  });

  static Color colorFor(SwipeAction kind) => switch (kind) {
    SwipeAction.delete => AppColors.pencilBright,
    SwipeAction.keep => AppColors.bone,
    SwipeAction.favourite => AppColors.edge,
    SwipeAction.skip => AppColors.boneMuted,
  };

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _MarkPainter(
            kind: kind,
            progress: progress.clamp(0.0, 1.0),
            color: color ?? colorFor(kind),
            strokeWidth: strokeWidth ?? math.max(2.5, size * 0.075),
          ),
        ),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  final SwipeAction kind;
  final double progress;
  final Color color;
  final double strokeWidth;

  _MarkPainter({
    required this.kind,
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  List<Path> _strokes(Size s) {
    final w = s.width, h = s.height;
    Offset p(double x, double y) => Offset(x * w, y * h);
    switch (kind) {
      case SwipeAction.delete:
        // Two crossing strokes, the second drawn a touch flatter.
        final a = Path()
          ..moveTo(p(.14, .12).dx, p(.14, .12).dy)
          ..quadraticBezierTo(
            p(.52, .46).dx,
            p(.50, .52).dy,
            p(.88, .88).dx,
            p(.88, .88).dy,
          );
        final b = Path()
          ..moveTo(p(.86, .16).dx, p(.86, .16).dy)
          ..quadraticBezierTo(
            p(.46, .50).dx,
            p(.50, .48).dy,
            p(.12, .86).dx,
            p(.12, .86).dy,
          );
        return [a, b];
      case SwipeAction.keep:
        // A loop that overshoots its start, the way a circled select does.
        final path = Path();
        const turns = 1.12;
        const steps = 64;
        for (var i = 0; i <= steps; i++) {
          final t = i / steps;
          final ang = -math.pi * 0.35 + t * turns * 2 * math.pi;
          final r = 0.40 - 0.035 * t; // spirals inward a little
          final pt = p(
            .5 + r * math.cos(ang) * 1.04,
            .5 + r * math.sin(ang) * 0.94,
          );
          i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
        }
        return [path];
      case SwipeAction.favourite:
        // A five-point star in one continuous stroke.
        final path = Path();
        for (var i = 0; i <= 5; i++) {
          final ang = -math.pi / 2 + i * (4 * math.pi / 5);
          final pt = p(.5 + .42 * math.cos(ang), .54 + .42 * math.sin(ang));
          i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
        }
        return [path];
      case SwipeAction.skip:
        // A single pass-over stroke with a flick at the end.
        final path = Path()
          ..moveTo(p(.10, .55).dx, p(.10, .55).dy)
          ..cubicTo(
            p(.35, .42).dx,
            p(.35, .42).dy,
            p(.62, .62).dx,
            p(.62, .62).dy,
            p(.90, .46).dx,
            p(.90, .46).dy,
          );
        return [path];
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final strokes = _strokes(size);
    final metrics = [for (final s in strokes) ...s.computeMetrics()];
    final total = metrics.fold<double>(0, (sum, m) => sum + m.length);
    var remaining = total * progress;

    final body = Paint()
      ..color = color.withValues(alpha: 0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final m in metrics) {
      if (remaining <= 0) break;
      final len = math.min(remaining, m.length);
      final seg = m.extractPath(0, len);
      canvas.drawPath(seg, body);
      remaining -= len;
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.progress != progress ||
      old.kind != kind ||
      old.color != color ||
      old.strokeWidth != strokeWidth;
}
