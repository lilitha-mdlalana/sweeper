import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/format_bytes.dart';
import '../../../core/utils/format_count.dart';
import '../../../core/utils/share_media.dart';
import '../../../core/widgets/film_frame.dart';
import '../../../core/widgets/grease_pencil_mark.dart';
import '../domain/gallery_state.dart';
import '../domain/media_item.dart';
import '../domain/swipe_action.dart';
import '../../deletion/presentation/deletion_providers.dart';
import '../../video_cleaner/presentation/video_cleaner_screen.dart';
import 'done_screen.dart';
import 'gallery_providers.dart';
import 'swipe_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final VoidCallback onReviewDeletions;

  const HomeScreen({super.key, required this.onReviewDeletions});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  StreamSubscription<SwipeAction>? _sub;
  final _cardKey = GlobalKey<SwipeCardState>();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      _sub = ref.read(galleryProvider.notifier).lastSwipeEvents.listen((action) {
        if (!mounted) return;
        final justActed = ref.read(galleryProvider).value?.lastActedItem;
        if (action == SwipeAction.delete && justActed != null) {
          ref.read(deletionQueueProvider.notifier).add(justActed);
          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              duration: const Duration(seconds: 4),
              // An action would otherwise keep the snackbar up until
              // dismissed; undo is a convenience, the button row has it too.
              persist: false,
              // Floating, with a bottom margin that clears the action row so
              // Delete / Undo / Keep stay tappable while the snackbar is up.
              behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.only(bottom: 96, left: 16, right: 16),
              content: const Text('Photo marked for deletion'),
              action: SnackBarAction(
                label: 'UNDO',
                onPressed: () {
                  ref.read(galleryProvider.notifier).undo();
                  ref.read(deletionQueueProvider.notifier).removeById(justActed.id);
                },
              ),
            ),
          );
        }
      });
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final galleryAsync = ref.watch(galleryProvider);

    ref.listen(galleryProvider, (previous, next) {
      // Reaching the end of the roll: an undo snackbar would sit over the
      // Done screen's buttons.
      // (A load error that ended the roll keeps its snackbar: it explains why.)
      if (next.value?.isDone == true &&
          previous?.value?.isDone != true &&
          next.value?.loadError == null &&
          mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
      }
      final error = next.value?.loadError;
      if (error == null || error == previous?.value?.loadError) return;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          key: const Key('load-error-snackbar'),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.only(bottom: 96, left: 16, right: 16),
          content: Text(error),
          action: SnackBarAction(
            label: 'RETRY',
            onPressed: () => ref.invalidate(galleryProvider),
          ),
        ),
      );
    });

    return Scaffold(
      key: const Key('home-screen'),
      body: SafeArea(
        child: galleryAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => _Message(
            title: 'Could not open your gallery.',
            body: '$e',
            action: OutlinedButton(
              onPressed: () => ref.invalidate(galleryProvider),
              child: const Text('Try again'),
            ),
          ),
          data: (state) {
            if (state.isEmpty) {
              return _Message(
                title: 'Nothing on the roll.',
                body: 'No photos to clean. Your gallery is empty.',
                action: OutlinedButton.icon(
                  onPressed: () => _openVideos(context),
                  icon: const Icon(Icons.videocam_outlined),
                  label: const Text('Check videos instead'),
                ),
              );
            }
            if (state.isDone) {
              return DoneScreen(
                totalReviewed: state.totalReviewed,
                totalMarkedForDeletion: state.totalMarkedForDeletion,
                bytesToReclaim: ref.watch(deletionQueueProvider).totalBytes,
                rejects: ref.watch(deletionQueueProvider).items,
                thumbnailFor: (item) =>
                    ref.read(mediaRepositoryProvider).getThumbnail(item),
                onReviewDeletions: widget.onReviewDeletions,
                onStartAgain: () => ref.invalidate(galleryProvider),
              );
            }
            final queue = ref.watch(deletionQueueProvider);
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(
                    state: state,
                    markedCount: queue.length,
                    markedBytes: queue.totalBytes,
                    onOpenVideos: () => _openVideos(context),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: state.queue.isEmpty
                          ? 0
                          : state.totalReviewed / state.queue.length,
                      minHeight: 3,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(child: _CardStack(state: state, ref: ref, cardKey: _cardKey)),
                  const SizedBox(height: 16),
                  _ActionRow(ref: ref, cardKey: _cardKey),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _openVideos(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => VideoCleanerScreen(
        onReviewDeletions: () {
          Navigator.of(context).pop();
          widget.onReviewDeletions();
        },
      ),
    ));
  }
}

class _Header extends StatelessWidget {
  final GalleryState state;
  final int markedCount;
  final int markedBytes;
  final VoidCallback onOpenVideos;

  const _Header({
    required this.state,
    required this.markedCount,
    required this.markedBytes,
    required this.onOpenVideos,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Semantics(
            label: '${state.remaining} photos remaining',
            excludeSemantics: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(formatCount(state.remaining), style: AppTextStyles.display(size: 52)),
                  ),
                ),
                const SizedBox(width: 8),
                Text('remaining', style: AppTextStyles.bodySecondary(size: 15)),
              ],
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            IconButton(
              key: const Key('open-video-cleaner'),
              icon: const Icon(Icons.videocam_outlined),
              tooltip: 'Clean videos',
              onPressed: onOpenVideos,
              style: IconButton.styleFrom(side: const BorderSide(color: AppColors.outline)),
            ),
            const SizedBox(height: 6),
            Text('FRAME ${formatCount(state.totalReviewed + 1)}', style: AppTextStyles.edge(size: 12)),
            const SizedBox(height: 2),
            Text(
              markedCount == 0
                  ? 'NONE MARKED'
                  : markedBytes > 0
                      ? '$markedCount MARKED · ${formatBytes(markedBytes)}'
                      : '$markedCount MARKED',
              style: AppTextStyles.edge(
                size: 12,
                color: markedCount == 0 ? AppColors.boneMuted : AppColors.pencilBright,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  final String title;
  final String body;
  final Widget? action;
  const _Message({required this.title, required this.body, this.action});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(title, style: AppTextStyles.display(size: 40)),
          const SizedBox(height: 12),
          Text(body, style: AppTextStyles.bodySecondary(size: 16)),
          if (action != null) ...[const SizedBox(height: 24), action!],
        ],
      ),
    );
  }
}

class _CardStack extends StatelessWidget {
  final GalleryState state;
  final WidgetRef ref;
  final GlobalKey<SwipeCardState> cardKey;
  const _CardStack({required this.state, required this.ref, required this.cardKey});

  @override
  Widget build(BuildContext context) {
    final upcoming = <MediaItem>[
      for (var i = state.currentIndex; i < state.queue.length && i < state.currentIndex + 2; i++)
        state.queue[i],
    ];
    if (upcoming.isEmpty) {
      // The queue is momentarily drained while the next page loads. Show a
      // spinner rather than a blank, inert card area.
      return const Center(
        key: Key('card-stack-loading'),
        child: CircularProgressIndicator(),
      );
    }

    final frameNo = state.totalReviewed + 1;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (upcoming.length > 1)
          // The next frame waits underneath, a step smaller, and grows into
          // place when the top frame is thrown off.
          Transform.scale(
            scale: 0.94,
            child: Opacity(
              opacity: 0.5,
              child: _MediaFrame(item: upcoming[1], frameNo: frameNo + 1),
            ),
          ),
        TweenAnimationBuilder<double>(
          key: ValueKey('enter-${upcoming[0].id}'),
          tween: Tween(begin: upcoming.length > 1 || state.totalReviewed > 0 ? 0.94 : 1, end: 1),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
          child: SwipeCard(
            key: cardKey,
            onSwiped: (action) => ref.read(galleryProvider.notifier).swipe(action),
            overlayBuilder: (context, action, progress) => action == null
                ? const SizedBox.shrink()
                : Center(
                    // Drawn faint while the drag could still snap back; it
                    // inks in fully once letting go would commit.
                    child: Opacity(
                      opacity: progress >= 1 ? 1 : 0.55,
                      child: GreasePencilMark(
                        kind: action,
                        progress: progress,
                        size: 180,
                      ),
                    ),
                  ),
            child: _MediaFrame(item: upcoming[0], frameNo: frameNo, isCurrent: true),
          ),
        ),
      ],
    );
  }
}

/// Auto-skips a card whose thumbnail resolved to null, but only while that
/// exact card is still the front card.
///
/// The skip runs in a microtask queued during build, so by the time it fires
/// the user may already have swiped this card away; without this guard the
/// skip would land on the next, perfectly good photo.
void autoSkipIfStillCurrent({
  required GalleryState? state,
  required MediaItem item,
  required VoidCallback skip,
}) {
  if (state?.currentItem?.id != item.id) return;
  skip();
}

const _months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];

String _edgeDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1]} ${d.year.toString().substring(2)}';

class _MediaFrame extends ConsumerWidget {
  final MediaItem item;
  final int frameNo;
  final bool isCurrent;
  const _MediaFrame({required this.item, required this.frameNo, this.isCurrent = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(mediaRepositoryProvider);
    return Semantics(
      image: true,
      label: 'Photo taken ${_edgeDate(item.dateTaken)}',
      child: FilmFrame(
        edgeLeft: '▸ ${formatCount(frameNo)}   ${_edgeDate(item.dateTaken)}',
        // Photo sizes aren't read from MediaStore up front (0), so only
        // print a size when one is known.
        edgeRight: item.sizeBytes > 0 ? formatBytes(item.sizeBytes).toUpperCase() : null,
        child: FutureBuilder<Uint8List?>(
          future: repo.getThumbnail(item, size: 900),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.data == null) {
              if (isCurrent) {
                Future.microtask(() => autoSkipIfStillCurrent(
                      state: ref.read(galleryProvider).value,
                      item: item,
                      skip: () =>
                          ref.read(galleryProvider.notifier).swipe(SwipeAction.skip),
                    ));
              }
              return const Center(
                child: Icon(Icons.image_not_supported_outlined, color: AppColors.boneMuted),
              );
            }
            return Image.memory(
              snapshot.data!,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              gaplessPlayback: true,
            );
          },
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final WidgetRef ref;
  final GlobalKey<SwipeCardState> cardKey;
  const _ActionRow({required this.ref, required this.cardKey});

  void _act(SwipeAction action) {
    final card = cardKey.currentState;
    if (card != null) {
      card.fling(action);
    } else {
      ref.read(galleryProvider.notifier).swipe(action);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: () => _act(SwipeAction.delete),
            icon: const Icon(Icons.close),
            label: const Text('Delete'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.pencil,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          tooltip: 'Undo last',
          onPressed: () {
            final lastItem = ref.read(galleryProvider).value?.lastActedItem;
            final lastAction = ref.read(galleryProvider).value?.lastAction;
            ref.read(galleryProvider.notifier).undo();
            if (lastAction == SwipeAction.delete && lastItem != null) {
              ref.read(deletionQueueProvider.notifier).removeById(lastItem.id);
            }
          },
          icon: const Icon(Icons.undo),
          style: IconButton.styleFrom(
            minimumSize: const Size(52, 56),
            side: const BorderSide(color: AppColors.outline),
          ),
        ),
        const SizedBox(width: 8),
        Builder(
          builder: (context) => IconButton(
            tooltip: 'Share',
            onPressed: () {
              final item = ref.read(galleryProvider).value?.currentItem;
              if (item == null) return;
              shareMediaItem(context, ref.read(mediaRepositoryProvider), item);
            },
            icon: const Icon(Icons.share_outlined),
            style: IconButton.styleFrom(
              minimumSize: const Size(52, 56),
              side: const BorderSide(color: AppColors.outline),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FilledButton.icon(
            onPressed: () => _act(SwipeAction.keep),
            icon: const Icon(Icons.check),
            label: const Text('Keep'),
            style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12)),
          ),
        ),
      ],
    );
  }
}
