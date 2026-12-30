import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/format_bytes.dart';
import '../../gallery/domain/media_item.dart';
import '../../gallery/presentation/gallery_providers.dart';
import '../../settings/presentation/settings_providers.dart';
import '../../video_cleaner/presentation/video_playback_controls.dart';
import 'deletion_providers.dart';

class MediaPreviewScreen extends ConsumerWidget {
  final MediaItem item;
  const MediaPreviewScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
            child: item.type == MediaType.video
                ? _VideoPreview(item: item)
                : _StillPreview(item: item),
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

class _StillPreview extends ConsumerStatefulWidget {
  final MediaItem item;
  const _StillPreview({required this.item});

  @override
  ConsumerState<_StillPreview> createState() => _StillPreviewState();
}

class _StillPreviewState extends ConsumerState<_StillPreview> {
  late final Future<Uint8List?> _bytes;

  bool get _isVideo => widget.item.type == MediaType.video;

  @override
  void initState() {
    super.initState();
    final repo = ref.read(mediaRepositoryProvider);
    _bytes = _isVideo
        ? repo.getThumbnail(widget.item, size: 1200)
        : repo.getOriginalBytes(widget.item);
  }

  @override
  Widget build(BuildContext context) => Center(
        child: FutureBuilder<Uint8List?>(
          future: _bytes,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const CircularProgressIndicator();
            }
            if (snapshot.data == null) {
              return Text(
                'Could not load this ${_isVideo ? 'video' : 'photo'}.',
                style: AppTextStyles.bodySecondary(size: 16),
              );
            }
            return InteractiveViewer(child: Image.memory(snapshot.data!));
          },
        ),
      );
}

/// Plays the video with the cleaner's own controls, so the last look before a
/// permanent delete is the real thing. Shows a still while loading, and keeps
/// it if the file can't be played.
class _VideoPreview extends ConsumerStatefulWidget {
  final MediaItem item;
  const _VideoPreview({required this.item});

  @override
  ConsumerState<_VideoPreview> createState() => _VideoPreviewState();
}

class _VideoPreviewState extends ConsumerState<_VideoPreview> {
  VideoPlayerController? _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    VideoPlayerController? controller;
    try {
      final file = await ref.read(mediaRepositoryProvider).getVideoFile(widget.item);
      if (!mounted) return;
      if (file == null) {
        setState(() => _failed = true);
        return;
      }
      controller = VideoPlayerController.file(file);
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      final settings = await ref.read(settingsProvider.future);
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _controller = controller);
      await applyPlaybackSettings(controller, settings);
      if (mounted) await controller.play();
    } catch (_) {
      // Once handed to _controller, dispose() owns it.
      if (_controller == null) await controller?.dispose();
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(settingsProvider, (_, next) {
      final controller = _controller;
      final settings = next.value;
      if (controller != null && settings != null) applyPlaybackSettings(controller, settings);
    });

    final controller = _controller;
    if (controller == null) {
      return Column(
        children: [
          Expanded(child: _StillPreview(item: widget.item)),
          if (_failed)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text('Could not play this video.', style: AppTextStyles.bodySecondary(size: 16)),
            ),
        ],
      );
    }
    return Column(
      children: [
        Expanded(
          child: VideoGestureSurface(
            controller: controller,
            child: Center(
              child: AspectRatio(
                aspectRatio: controller.value.aspectRatio,
                child: VideoPlayer(controller),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              VideoTimeLabel(
                controller: controller,
                fallbackDuration: Duration(milliseconds: widget.item.durationMs),
              ),
              VideoPlaybackControls(controller: controller),
            ],
          ),
        ),
      ],
    );
  }
}
