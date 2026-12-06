import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/format_bytes.dart';
import '../../../core/utils/format_count.dart';

class VideoEndScreen extends StatelessWidget {
  final int totalReviewed;
  final int totalMarkedForDeletion;
  final int storageToReclaimBytes;
  final VoidCallback onReviewDeletions;
  final VoidCallback onDone;

  const VideoEndScreen({
    super.key,
    required this.totalReviewed,
    required this.totalMarkedForDeletion,
    required this.storageToReclaimBytes,
    required this.onReviewDeletions,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    final isCaughtUp = totalReviewed == 0 && totalMarkedForDeletion == 0;
    final hasMarked = totalMarkedForDeletion > 0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isCaughtUp ? "You're all caught up." : 'That was every video.',
            style: AppTextStyles.display(size: 48),
          ),
          const SizedBox(height: 12),
          Text(
            isCaughtUp
                ? 'No more videos to review.'
                : 'You went through ${formatCount(totalReviewed)} ${totalReviewed == 1 ? 'video' : 'videos'}. Nothing is deleted until you confirm in Review.',
            style: AppTextStyles.bodySecondary(size: 16),
          ),
          if (!isCaughtUp) ...[
            const SizedBox(height: 28),
            _Row(label: 'Videos reviewed', value: formatCount(totalReviewed)),
            _Row(label: 'Marked for deletion', value: formatCount(totalMarkedForDeletion), emphasis: hasMarked),
            if (storageToReclaimBytes > 0)
              _Row(label: 'Space to reclaim', value: formatBytes(storageToReclaimBytes), emphasis: hasMarked),
          ],
          const Spacer(),
          FilledButton(
            onPressed: onReviewDeletions,
            style: hasMarked
                ? FilledButton.styleFrom(backgroundColor: AppColors.pencil, foregroundColor: Colors.white)
                : null,
            child: const Text('Review deletions'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: onDone, child: const Text('Done')),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasis;
  const _Row({required this.label, required this.value, this.emphasis = false});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.hairline))),
        child: Row(children: [
          Expanded(child: Text(label, style: AppTextStyles.body(size: 16))),
          Text(value,
              style: AppTextStyles.display(size: 32, color: emphasis ? AppColors.pencilBright : AppColors.bone)),
        ]),
      );
}
