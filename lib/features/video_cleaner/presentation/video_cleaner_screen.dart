import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/format_bytes.dart';
import '../../../core/utils/share_media.dart';
import '../../gallery/presentation/gallery_providers.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/video_queue_state.dart';
import 'video_cleaner_providers.dart';
import 'video_controller_manager.dart';
import 'video_end_screen.dart';
import 'video_pager_item.dart';
import 'video_playback_controls.dart';

class VideoCleanerScreen extends ConsumerStatefulWidget {
  final VoidCallback onReviewDeletions;

  const VideoCleanerScreen({super.key, required this.onReviewDeletions});

  @override
  ConsumerState<VideoCleanerScreen> createState() => _VideoCleanerScreenState();
}

class _VideoCleanerScreenState extends ConsumerState<VideoCleanerScreen>
    with WidgetsBindingObserver {
  late final PageController _pageController;
  late final VideoControllerManager _controllerManager;
  int? _lastHandledPageIndex;
  bool _wasAtEnd = false;
  int _settleGeneration = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _controllerManager = VideoControllerManager(ref.read(mediaRepositoryProvider));
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState appState) {
    if (appState == AppLifecycleState.paused) {
      final current = ref.read(videoQueueProvider).value?.currentItem;
      if (current != null) {
        _controllerManager.controllerFor(current.id)?.pause();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    _controllerManager.disposeAll();
    super.dispose();
  }

  Future<void> _handlePageSettled(VideoQueueState state) async {
    if (_lastHandledPageIndex == state.currentPageIndex) return;
    _lastHandledPageIndex = state.currentPageIndex;
    // A fast swipe can start a second settle pass before this one's awaits
    // resolve. The generation token lets a superseded pass detect that and
    // skip its own play()/setState — otherwise it can resume after a newer
    // pass already paused everything else and silently keep the old video
    // playing off-screen.
    final myGeneration = ++_settleGeneration;

    for (final id in _controllerManager.cachedIds) {
      if (id != state.currentItem?.id) {
        _controllerManager.controllerFor(id)?.pause();
      }
    }
    await _controllerManager.preloadNeighbors(state.items, state.currentPageIndex);

    if (myGeneration != _settleGeneration) {
      // Superseded. Re-trim to the latest known window so this pass's
      // late-arriving neighbor fetches don't linger outside it; the newer
      // pass owns play()/setState from here.
      final latest = ref.read(videoQueueProvider).value;
      if (latest != null) {
        _controllerManager.trimTo(neighborIds(latest.items, latest.currentPageIndex));
      }
      return;
    }
    if (!mounted) return;

    final current = state.currentItem;
    if (current != null) {
      final controller = _controllerManager.controllerFor(current.id);
      if (controller != null) {
        await applyPlaybackSettings(
          controller,
          ref.read(settingsProvider).value ?? const AppSettings(),
        );
        // Swiped on while that was being applied: don't start the old video.
        if (myGeneration != _settleGeneration || !mounted) return;
        await controller.play();
      }
    }
    if (myGeneration != _settleGeneration || !mounted) return;
    setState(() {});

    if (state.isAtEnd && !_wasAtEnd) {
      HapticFeedback.mediumImpact();
    }
    _wasAtEnd = state.isAtEnd;
  }

  void _decideAndAdvance(VideoDecision decision) {
    final state = ref.read(videoQueueProvider).value;
    final current = state?.currentItem;
    if (current == null) return;

    decision == VideoDecision.delete
        ? HapticFeedback.mediumImpact()
        : HapticFeedback.lightImpact();
    ref.read(videoQueueProvider.notifier).decide(current.id, decision);

    if (decision == VideoDecision.delete && mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 4),
          persist: false,
          // Clears VideoPagerItem's Delete/Keep row and the playback controls
          // under it, so all of them stay tappable while it's up.
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.only(bottom: 250, left: 16, right: 16),
          content: const Text('Video marked for deletion'),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () => ref.read(videoQueueProvider.notifier).undoFor(current.id),
          ),
        ),
      );
    }

    if (_pageController.hasClients && state!.currentPageIndex < state.items.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final videoAsync = ref.watch(videoQueueProvider);

    ref.listen(videoQueueProvider, (previous, next) {
      final state = next.value;
      if (state == null) return;
      _handlePageSettled(state);
    });

    ref.listen(settingsProvider, (_, next) {
      final settings = next.value;
      final current = ref.read(videoQueueProvider).value?.currentItem;
      if (settings == null || current == null) return;
      final controller = _controllerManager.controllerFor(current.id);
      if (controller != null) applyPlaybackSettings(controller, settings);
    });

    return Scaffold(
      key: const Key('video-cleaner-screen'),
      backgroundColor: AppColors.rebate,
      body: SafeArea(
        child: videoAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Could not load videos: $e', style: AppTextStyles.bodySecondary(size: 16)),
            ),
          ),
          data: (state) {
            if (state.isEmpty) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Align(alignment: Alignment.centerLeft, child: BackButton()),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text('No videos here.', style: AppTextStyles.display(size: 40)),
                          const SizedBox(height: 12),
                          Text(
                            'Sweep found no videos on this phone. New ones will show up here.',
                            style: AppTextStyles.bodySecondary(size: 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }
            if (state.isSessionComplete) {
              return VideoEndScreen(
                totalReviewed: state.reviewedCount,
                totalMarkedForDeletion: state.markedForDeletionCount,
                storageToReclaimBytes: state.storageToReclaimBytes,
                onReviewDeletions: widget.onReviewDeletions,
                onDone: () => Navigator.of(context).pop(),
              );
            }
            // The PageView is torn down while the end screen is showing (and
            // rebuilt from scratch, always at page 0, if the user undoes back
            // into an incomplete session). Resync it to the real position
            // once it reattaches, rather than leaving the visible page out of
            // step with state.currentPageIndex.
            if (_pageController.hasClients &&
                _pageController.page != null &&
                _pageController.page!.round() != state.currentPageIndex) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (_pageController.hasClients) {
                  _pageController.jumpToPage(state.currentPageIndex);
                }
              });
            }
            return Column(
              children: [
                _Header(state: state),
                Expanded(
                  child: PageView.builder(
                    key: const Key('video-pager'),
                    controller: _pageController,
                    scrollDirection: Axis.vertical,
                    itemCount: state.items.length,
                    onPageChanged: (index) =>
                        ref.read(videoQueueProvider.notifier).setCurrentPage(index),
                    itemBuilder: (context, index) {
                      final item = state.items[index];
                      return VideoPagerItem(
                        key: ValueKey(item.id),
                        item: item,
                        controller: _controllerManager.controllerFor(item.id),
                        onDelete: () => _decideAndAdvance(VideoDecision.delete),
                        onKeep: () => _decideAndAdvance(VideoDecision.keep),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  final VideoQueueState state;
  const _Header({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final marked = state.markedForDeletionCount;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 8, 4),
      child: Row(
        children: [
          const BackButton(),
          Text('Videos', style: AppTextStyles.body(size: 20, weight: FontWeight.w700)),
          const SizedBox(width: 10),
          Text('${state.currentPageIndex + 1} / ${state.totalCount}', style: AppTextStyles.edge(size: 13)),
          const Spacer(),
          Text(
            marked == 0
                ? 'NONE MARKED'
                : state.storageToReclaimBytes > 0
                    ? '$marked MARKED · ${formatBytes(state.storageToReclaimBytes)}'
                    : '$marked MARKED',
            style: AppTextStyles.edge(
              size: 12,
              color: marked == 0 ? AppColors.boneMuted : AppColors.pencilBright,
            ),
          ),
          IconButton(
            key: const Key('share-current-video'),
            tooltip: 'Share',
            onPressed: () {
              final item = state.currentItem;
              if (item == null) return;
              shareMediaItem(context, ref.read(mediaRepositoryProvider), item);
            },
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
    );
  }
}
