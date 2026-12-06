import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/format_bytes.dart';
import '../../gallery/domain/media_item.dart';
import '../../gallery/presentation/gallery_providers.dart';
import 'deletion_providers.dart';

class MediaPreviewScreen extends ConsumerWidget {
  final MediaItem item;
  const MediaPreviewScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(mediaRepositoryProvider);
    final isMarked = ref.watch(deletionQueueProvider).items.any((i) => i.id == item.id);
    final d = item.dateTaken;
    return Scaffold(
      backgroundColor: AppColors.rebate,
      appBar: AppBar(
        backgroundColor: AppColors.rebate,
        title: Text(
          item.sizeBytes > 0
              ? '${d.day}.${d.month}.${d.year}  ·  ${formatBytes(item.sizeBytes)}'
              : '${d.day}.${d.month}.${d.year}',
          style: AppTextStyles.edge(size: 14),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: FutureBuilder<Uint8List?>(
                future: item.type == MediaType.video
                    ? repo.getThumbnail(item, size: 1200)
                    : repo.getOriginalBytes(item),
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const CircularProgressIndicator();
                  }
                  if (snapshot.data == null) {
                    return Text('Could not load this photo.', style: AppTextStyles.bodySecondary(size: 16));
                  }
                  return InteractiveViewer(child: Image.memory(snapshot.data!));
                },
              ),
            ),
          ),
          SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: SizedBox(
              width: double.infinity,
              child: isMarked
                  ? OutlinedButton.icon(
                      onPressed: () {
                        ref.read(deletionQueueProvider.notifier).removeById(item.id);
                        Navigator.of(context).maybePop();
                      },
                      icon: const Icon(Icons.undo),
                      label: const Text('Unmark and keep'),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}
