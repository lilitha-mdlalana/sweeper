import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/format_bytes.dart';
import '../../../core/utils/format_count.dart';
import '../../../core/widgets/contact_sheet.dart';
import '../../../core/widgets/grease_pencil_mark.dart';
import '../../gallery/domain/media_item.dart';
import '../../gallery/domain/swipe_action.dart';
import '../../gallery/domain/delete_result.dart';
import '../../gallery/presentation/gallery_providers.dart';
import '../../settings/presentation/settings_providers.dart';
import 'confirm_delete_dialog.dart';
import 'deletion_providers.dart';
import 'media_preview_screen.dart';

class ReviewScreen extends ConsumerWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(deletionQueueProvider);
    final repo = ref.read(mediaRepositoryProvider);
    final countLabel = queue.length == 1
        ? '1 item'
        : '${formatCount(queue.length)} items';

    return Scaffold(
      key: const Key('review-screen'),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      'To delete',
                      style: AppTextStyles.display(size: 44),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        countLabel,
                        style: AppTextStyles.edge(
                          size: 13,
                          color: queue.isEmpty
                              ? AppColors.boneMuted
                              : AppColors.pencilBright,
                        ),
                      ),
                      if (queue.totalBytes > 0)
                        Text(
                          formatBytes(queue.totalBytes),
                          style: AppTextStyles.edge(
                            size: 13,
                            color: AppColors.boneMuted,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              child: Text(
                queue.isEmpty
                    ? 'Swipe left on a photo, or tap Delete, to mark it. It waits here until you delete it for good.'
                    : 'Tap a frame to look closer. Nothing is removed until you confirm.',
                style: AppTextStyles.bodySecondary(size: 15),
              ),
            ),
            Expanded(
              child: queue.isEmpty
                  ? const _EmptySheet()
                  : LayoutBuilder(
                      builder: (context, c) {
                        // Three frames a strip; four once there is room, so a
                        // big cull still reads as one sheet.
                        final columns = c.maxWidth >= 560 ? 4 : 3;
                        final rows = (queue.length / columns).ceil();
                        return ListView.separated(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                          itemCount: rows,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, row) {
                            final first = row * columns;
                            final items = queue.items
                                .skip(first)
                                .take(columns)
                                .toList();
                            return ContactStrip(
                              columns: columns,
                              edges: [
                                for (var i = 0; i < items.length; i++)
                                  items[i].sizeBytes > 0
                                      ? '▸ ${first + i + 1}  ${formatBytes(items[i].sizeBytes).toUpperCase()}'
                                      : '▸ ${first + i + 1}',
                              ],
                              frames: [
                                for (var i = 0; i < items.length; i++)
                                  _RejectFrame(
                                    item: items[i],
                                    index: first + i + 1,
                                    thumbnail: repo.getThumbnail(items[i]),
                                    onOpen: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            MediaPreviewScreen(item: items[i]),
                                      ),
                                    ),
                                    onUnmark: () => ref
                                        .read(deletionQueueProvider.notifier)
                                        .removeById(items[i].id),
                                  ),
                              ],
                            );
                          },
                        );
                      },
                    ),
            ),
            if (queue.isNotEmpty)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.hairline)),
                ),
                child: Builder(
                  builder: (context) {
                    final restore = OutlinedButton.icon(
                      onPressed: () =>
                          ref.read(deletionQueueProvider.notifier).restoreAll(),
                      icon: const Icon(Icons.undo),
                      label: const Text('Restore all'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                      ),
                    );
                    final delete = FilledButton(
                      onPressed: () =>
                          _handleDeletePermanently(context, ref, queue.length),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.pencil,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Delete permanently'),
                    );
                    // Side by side the labels only fit at default text size;
                    // larger system text stacks them so neither wraps.
                    if (MediaQuery.textScalerOf(context).scale(1) > 1.1) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [delete, const SizedBox(height: 8), restore],
                      );
                    }
                    return Row(
                      children: [
                        restore,
                        const SizedBox(width: 8),
                        Expanded(child: delete),
                      ],
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleDeletePermanently(
    BuildContext context,
    WidgetRef ref,
    int count,
  ) async {
    final confirmBeforeDelete =
        ref.read(settingsProvider).value?.confirmBeforeDelete ?? true;
    if (confirmBeforeDelete) {
      final confirmed = await showConfirmDeleteDialog(
        context,
        itemCount: count,
        totalBytes: ref.read(deletionQueueProvider).totalBytes,
      );
      if (confirmed != true) return;
    }

    final queue = ref.read(deletionQueueProvider);
    final repo = ref.read(mediaRepositoryProvider);

    final DeleteResult result;
    try {
      result = await repo.deleteMedia(queue.items);
    } catch (_) {
      // The platform delete can fail (app backgrounded mid system dialog,
      // MediaStore error). The queue is left intact, which is safe — the user
      // just needs to be told nothing was removed.
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          key: Key('delete-failed-snackbar'),
          content: Text('Deletion failed. Nothing was removed.'),
        ),
      );
      return;
    }

    final notifier = ref.read(deletionQueueProvider.notifier);
    for (final id in result.deletedIds) {
      notifier.removeById(id);
    }

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.successCount == result.totalCount
              ? '${formatCount(result.successCount)} deleted for good'
              : '${result.successCount} of ${result.totalCount} deleted. The rest are still marked.',
        ),
      ),
    );
  }
}

/// A marked frame on the sheet: the X is drawn across the picture, as a
/// grease pencil would be on a printed contact sheet.
class _RejectFrame extends StatelessWidget {
  final MediaItem item;
  final int index;
  final Future<Uint8List?> thumbnail;
  final VoidCallback onOpen;
  final VoidCallback onUnmark;

  const _RejectFrame({
    required this.item,
    required this.index,
    required this.thumbnail,
    required this.onOpen,
    required this.onUnmark,
  });

  @override
  Widget build(BuildContext context) {
    final isVideo = item.type == MediaType.video;
    return LayoutBuilder(
      builder: (context, c) {
        final markSize = c.maxWidth * 0.7;
        return Stack(
          fit: StackFit.expand,
          children: [
            Semantics(
              button: true,
              label:
                  '${isVideo ? 'Video' : 'Photo'} $index, marked to delete. Open preview',
              child: GestureDetector(
                onTap: onOpen,
                child: FutureBuilder<Uint8List?>(
                  future: thumbnail,
                  builder: (context, snapshot) => snapshot.data == null
                      ? const SizedBox.expand()
                      : Image.memory(
                          snapshot.data!,
                          fit: BoxFit.cover,
                          gaplessPlayback: true,
                        ),
                ),
              ),
            ),
            IgnorePointer(
              child: Center(
                child: GreasePencilMark(
                  kind: SwipeAction.delete,
                  size: markSize,
                  strokeWidth: (markSize / 14).clamp(4.0, 9.0),
                ),
              ),
            ),
            if (isVideo)
              const Positioned(
                left: 6,
                bottom: 6,
                child: Icon(
                  Icons.videocam,
                  size: 18,
                  color: AppColors.bone,
                  shadows: [Shadow(color: Colors.black, blurRadius: 6)],
                ),
              ),
            Positioned(
              top: 0,
              right: 0,
              child: IconButton(
                key: Key('remove-tile-${item.id}'),
                tooltip: 'Unmark, keep this one',
                onPressed: onUnmark,
                icon: Container(
                  width: 26,
                  height: 26,
                  decoration: const BoxDecoration(
                    color: Color(0xCC0E0E0D),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.undo,
                    color: AppColors.bone,
                    size: 16,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _EmptySheet extends StatelessWidget {
  const _EmptySheet();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Align(
        alignment: Alignment.topLeft,
        child: Row(
          children: [
            for (var i = 0; i < 3; i++) ...[
              Expanded(
                child: AspectRatio(
                  aspectRatio: 0.78,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.hairline),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
              if (i < 2) const SizedBox(width: 6),
            ],
          ],
        ),
      ),
    );
  }
}
