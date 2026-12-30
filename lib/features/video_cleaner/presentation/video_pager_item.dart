import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/format_bytes.dart';
import '../../../core/utils/format_duration.dart';
import '../../../core/widgets/grease_pencil_mark.dart';
import '../../gallery/domain/swipe_action.dart';
import '../../gallery/domain/media_item.dart';
import '../../gallery/domain/media_repository.dart';
import '../../gallery/presentation/gallery_providers.dart';
import 'video_playback_controls.dart';

const int kLargeFileThresholdBytes = 500 * 1024 * 1024; // 500 MB
const double kDeleteSwipeThreshold = 100;

String _formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')} ${_monthName(d.month).toUpperCase()} ${d.year}';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];
String _monthName(int month) => _months[month - 1];

class VideoPagerItem extends ConsumerStatefulWidget {
  final MediaItem item;
  final VideoPlayerController? controller;
  final VoidCallback onDelete;
  final VoidCallback onKeep;

  const VideoPagerItem({
    super.key,
    required this.item,
    required this.controller,
    required this.onDelete,
    required this.onKeep,
  });

  @override
  ConsumerState<VideoPagerItem> createState() => _VideoPagerItemState();
}

class _VideoPagerItemState extends ConsumerState<VideoPagerItem> {
  double _dragDx = 0;
  bool _dragging = false;

  static const _deadZone = 8.0;

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    final candidate = _dragDx + details.delta.dx;
    // Ignore tiny jitter below the dead zone so an intended tap never reads
    // as the start of a drag.
    if (!_dragging && candidate.abs() < _deadZone) return;
    setState(() {
      _dragging = true;
      _dragDx = candidate;
    });
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    final dx = _dragDx;
    setState(() {
      _dragging = false;
      _dragDx = 0;
    });
    if (dx <= -kDeleteSwipeThreshold) {
      widget.onDelete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.read(mediaRepositoryProvider);
    final controller = widget.controller;
    final effectiveDx = _dragging ? _dragDx.clamp(-double.infinity, 0.0) : 0.0;
    final deleteOpacity = (-effectiveDx / kDeleteSwipeThreshold).clamp(0.0, 1.0);

    return GestureDetector(
      onHorizontalDragUpdate: _onHorizontalDragUpdate,
      onHorizontalDragEnd: _onHorizontalDragEnd,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(color: AppColors.rebate),
          VideoGestureSurface(
            controller: controller,
            child: Transform.translate(
              offset: Offset(effectiveDx, 0),
              child: Center(
                child: controller != null && controller.value.isInitialized
                    ? AspectRatio(
                        aspectRatio: controller.value.aspectRatio,
                        child: VideoPlayer(controller),
                      )
                    : _PosterFallback(repo: repo, item: widget.item),
              ),
            ),
          ),
          if (deleteOpacity > 0)
            IgnorePointer(
              child: Center(
                child: Transform.translate(
                  offset: Offset(effectiveDx * 0.4, 0),
                  child: GreasePencilMark(kind: SwipeAction.delete, progress: deleteOpacity, size: 200),
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: DecoratedBox(
              // Already dark by the time it reaches the text under the buttons.
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0, 0.35, 1],
                  colors: [Color(0x000E0E0D), Color(0xCC0E0E0D), Color(0xE60E0E0D)],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _ActionRow(onDelete: widget.onDelete, onKeep: widget.onKeep),
                  ),
                  _BottomInfo(item: widget.item, controller: controller),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PosterFallback extends StatelessWidget {
  final MediaRepository repo;
  final MediaItem item;
  const _PosterFallback({required this.repo, required this.item});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: repo.getThumbnail(item),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.data == null) {
          return const Center(
            child: Icon(Icons.videocam_off_outlined, color: AppColors.boneMuted, size: 48),
          );
        }
        return Image.memory(snapshot.data!, fit: BoxFit.contain);
      },
    );
  }
}

class _BottomInfo extends StatelessWidget {
  final MediaItem item;
  final VideoPlayerController? controller;
  const _BottomInfo({required this.item, required this.controller});

  @override
  Widget build(BuildContext context) {
    final isLarge = item.sizeBytes > kLargeFileThresholdBytes;
    final duration = controller?.value.isInitialized == true
        ? controller!.value.duration
        : Duration(milliseconds: item.durationMs);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(item.sizeBytes > 0 ? formatBytes(item.sizeBytes) : formatDuration(duration),
                  style: AppTextStyles.display(
                    size: 28,
                    color: isLarge ? AppColors.pencilBright : AppColors.bone,
                  )),
              if (isLarge) ...[
                const SizedBox(width: 8),
                Text('LARGE FILE', style: AppTextStyles.edge(size: 11, color: AppColors.pencilBright)),
              ],
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: VideoTimeLabel(controller: controller, fallbackDuration: duration),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(_formatDate(item.dateTaken), style: AppTextStyles.edge(size: 12)),
          VideoPlaybackControls(controller: controller),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final VoidCallback onDelete;
  final VoidCallback onKeep;
  const _ActionRow({required this.onDelete, required this.onKeep});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: onDelete,
            icon: const Icon(Icons.close),
            label: const Text('Delete'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.pencil,
              foregroundColor: Colors.white,
            ),
          ),
        ),
        SizedBox(
          width: 72,
          // Sits on live video, so it carries its own dark chip rather than
          // trusting whatever frame is underneath for contrast.
          child: ExcludeSemantics(
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.rebate.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 2, 8, 6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.keyboard_arrow_up, color: AppColors.bone, size: 20),
                      Text('NEXT', style: AppTextStyles.edge(size: 11, color: AppColors.bone)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: FilledButton.icon(
            onPressed: onKeep,
            icon: const Icon(Icons.check),
            label: const Text('Keep'),
          ),
        ),
      ],
    );
  }
}
