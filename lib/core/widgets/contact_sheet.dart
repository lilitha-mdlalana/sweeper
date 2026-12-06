import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'film_frame.dart';

/// One strip of a contact sheet: [columns] frames side by side on the film
/// rebate, sprocket holes above and below, amber edge print under each frame.
///
/// Rows with fewer frames than [columns] keep the frame width, so a sheet's
/// last strip lines up with the ones above it, as a cut length of film would.
class ContactStrip extends StatelessWidget {
  final List<Widget> frames;
  final List<String?> edges;
  final int columns;
  final double frameAspect;

  const ContactStrip({
    super.key,
    required this.frames,
    this.edges = const [],
    this.columns = 3,
    this.frameAspect = 0.78,
  }) : assert(frames.length <= columns);

  static const topBand = 20.0;
  static const _side = 8.0;
  static const _gap = 6.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final frameW =
            (c.maxWidth - 2 * _side - (columns - 1) * _gap) / columns;
        final frameH = frameW / frameAspect;
        // Edge print, then the sprocket row (7 tall, 7 from the edge): the
        // band grows with the system font size so the two never collide.
        final edgeLine = MediaQuery.textScalerOf(context).scale(10.5) * 1.35;
        final bottomBand = 5 + edgeLine + 4 + 14;
        return SizedBox(
          height: topBand + frameH + bottomBand,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.strip,
              borderRadius: BorderRadius.circular(6),
            ),
            child: CustomPaint(
              painter: const SprocketPainter(topBand: topBand),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(_side, topBand, _side, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < frames.length; i++) ...[
                      if (i > 0) const SizedBox(width: _gap),
                      SizedBox(
                        width: frameW,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              height: frameH,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(2),
                                child: ColoredBox(
                                  color: AppColors.raised,
                                  child: frames[i],
                                ),
                              ),
                            ),
                            if (i < edges.length && edges[i] != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 5, left: 2),
                                child: Text(
                                  edges[i]!,
                                  maxLines: 1,
                                  overflow: TextOverflow.clip,
                                  softWrap: false,
                                  style: AppTextStyles.edge(size: 10.5),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
