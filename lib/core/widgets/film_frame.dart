import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// A single frame on a strip of film: sprocket holes along the top and
/// bottom rebate, the image in the middle, and amber edge print under it.
class FilmFrame extends StatelessWidget {
  final Widget child;
  final String? edgeLeft;
  final String? edgeRight;
  final double radius;

  const FilmFrame({
    super.key,
    required this.child,
    this.edgeLeft,
    this.edgeRight,
    this.radius = 10,
  });

  static const _topBand = 22.0;
  static const _bottomBand = 40.0;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.strip,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(
            color: Color(0x99000000),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: CustomPaint(
        painter: const SprocketPainter(topBand: _topBand),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, _topBand, 10, 0),
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: ColoredBox(color: AppColors.raised, child: child),
                ),
              ),
              SizedBox(
                height: _bottomBand,
                child: Padding(
                  padding: const EdgeInsets.only(top: 5, left: 4, right: 4),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Row(
                      children: [
                        if (edgeLeft != null)
                          Expanded(
                            child: Text(
                              edgeLeft!,
                              maxLines: 1,
                              overflow: TextOverflow.fade,
                              softWrap: false,
                              style: AppTextStyles.edge(size: 11),
                            ),
                          ),
                        if (edgeRight != null)
                          Text(edgeRight!, style: AppTextStyles.edge(size: 11)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sprocket holes punched through the rebate along the top and bottom edges,
/// cut to the page ground so the strip reads as a strip, not a card.
class SprocketPainter extends CustomPainter {
  final double topBand;
  const SprocketPainter({required this.topBand});

  @override
  void paint(Canvas canvas, Size size) {
    final hole = Paint()..color = AppColors.rebate;
    const w = 11.0, h = 7.0, gap = 13.0;
    final count = ((size.width - 20) / (w + gap)).floor();
    if (count <= 0) return;
    final span = count * w + (count - 1) * gap;
    final start = (size.width - span) / 2;
    final topY = (topBand - h) / 2;
    final bottomY = size.height - h - 7;
    for (var i = 0; i < count; i++) {
      final x = start + i * (w + gap);
      for (final y in [topY, bottomY]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, w, h),
            const Radius.circular(2),
          ),
          hole,
        );
      }
    }
  }

  @override
  bool shouldRepaint(SprocketPainter old) => old.topBand != topBand;
}
