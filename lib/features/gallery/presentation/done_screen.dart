import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/format_bytes.dart';
import '../../../core/utils/format_count.dart';
import '../../../core/widgets/contact_sheet.dart';
import '../../../core/widgets/grease_pencil_mark.dart';
import '../domain/media_item.dart';
import '../domain/swipe_action.dart';

class DoneScreen extends StatelessWidget {
  final int totalReviewed;
  final int totalMarkedForDeletion;
  final int bytesToReclaim;

  /// The marked frames, shown as the culled roll. Empty hides the sheet.
  final List<MediaItem> rejects;
  final Future<Uint8List?> Function(MediaItem item)? thumbnailFor;
  final VoidCallback onReviewDeletions;
  final VoidCallback onStartAgain;

  const DoneScreen({
    super.key,
    required this.totalReviewed,
    required this.totalMarkedForDeletion,
    this.bytesToReclaim = 0,
    this.rejects = const [],
    this.thumbnailFor,
    required this.onReviewDeletions,
    required this.onStartAgain,
  });

  static const _columns = 4;
  static const _maxStrips = 2;

  @override
  Widget build(BuildContext context) {
    final kept = totalReviewed - totalMarkedForDeletion;
    final hasMarked = totalMarkedForDeletion > 0;
    final shown = rejects.take(_columns * _maxStrips).toList();
    final more = rejects.length - shown.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 32, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text("You're done.", style: AppTextStyles.display(size: 52)),
                const SizedBox(height: 12),
                Text(
                  'You went through ${formatCount(totalReviewed)} ${totalReviewed == 1 ? 'photo' : 'photos'}. '
                  '${hasMarked ? 'Nothing is deleted until you confirm in Review.' : 'Nothing was marked.'}',
                  style: AppTextStyles.bodySecondary(size: 16),
                ),
                const SizedBox(height: 28),
                _TallyRow(
                  mark: SwipeAction.keep,
                  label: 'Kept',
                  value: formatCount(kept),
                ),
                _TallyRow(
                  mark: SwipeAction.delete,
                  label: 'Marked for deletion',
                  value: formatCount(totalMarkedForDeletion),
                  emphasis: hasMarked,
                ),
                if (bytesToReclaim > 0)
                  _TallyRow(
                    label: 'Space to reclaim',
                    value: formatBytes(bytesToReclaim),
                    emphasis: true,
                  ),
                if (shown.isNotEmpty && thumbnailFor != null) ...[
                  const SizedBox(height: 28),
                  Semantics(
                    header: true,
                    child: Text(
                      'THE CULL',
                      style: AppTextStyles.edge(size: 12),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ExcludeSemantics(
                    child: Column(
                      children: [
                        for (var s = 0; s * _columns < shown.length; s++) ...[
                          if (s > 0) const SizedBox(height: 8),
                          ContactStrip(
                            columns: _columns,
                            frameAspect: 0.8,
                            edges: [
                              for (
                                var i = s * _columns;
                                i < shown.length && i < (s + 1) * _columns;
                                i++
                              )
                                // The last frame carries the overflow count, as
                                // edge print does at the end of a roll.
                                i == shown.length - 1 && more > 0
                                    ? '▸ ${i + 1}  +${formatCount(more)}'
                                    : '▸ ${i + 1}',
                            ],
                            frames: [
                              for (
                                var i = s * _columns;
                                i < shown.length && i < (s + 1) * _columns;
                                i++
                              )
                                _CulledFrame(
                                  thumbnail: thumbnailFor!(shown[i]),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton(
                onPressed: onReviewDeletions,
                style: hasMarked
                    ? FilledButton.styleFrom(
                        backgroundColor: AppColors.pencil,
                        foregroundColor: Colors.white,
                      )
                    : null,
                child: const Text('Review deletions'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: onStartAgain,
                child: const Text('Start again'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CulledFrame extends StatelessWidget {
  final Future<Uint8List?> thumbnail;
  const _CulledFrame({required this.thumbnail});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => Stack(
      fit: StackFit.expand,
      children: [
        FutureBuilder<Uint8List?>(
          future: thumbnail,
          builder: (context, snap) => snap.data == null
              ? const SizedBox.expand()
              : Image.memory(
                  snap.data!,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                ),
        ),
        Center(
          child: GreasePencilMark(
            kind: SwipeAction.delete,
            size: c.maxWidth * 0.7,
            strokeWidth: (c.maxWidth * 0.05).clamp(3.5, 7.0),
          ),
        ),
      ],
    ),
  );
}

class _TallyRow extends StatelessWidget {
  final SwipeAction? mark;
  final String label;
  final String value;
  final bool emphasis;

  const _TallyRow({
    this.mark,
    required this.label,
    required this.value,
    this.emphasis = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.hairline)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: mark == null
                ? null
                : Align(
                    alignment: Alignment.centerLeft,
                    child: GreasePencilMark(
                      kind: mark!,
                      size: 24,
                      strokeWidth: 3,
                    ),
                  ),
          ),
          Expanded(child: Text(label, style: AppTextStyles.body(size: 16))),
          Text(
            value,
            style: AppTextStyles.display(
              size: 32,
              color: emphasis ? AppColors.pencilBright : AppColors.bone,
            ),
          ),
        ],
      ),
    );
  }
}
