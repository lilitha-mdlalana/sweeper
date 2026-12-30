import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/format_duration.dart';
import '../../settings/presentation/settings_providers.dart';

const Duration kSeekStep = Duration(seconds: 10);
const double kHoldSpeed = 2;

String formatSpeed(double speed) =>
    '${speed == speed.roundToDouble() ? speed.toInt() : speed}×';

/// Pushes the remembered speed and mute choice onto [controller]. Controllers
/// are created fresh per video, so this has to run before each one plays.
Future<void> applyPlaybackSettings(VideoPlayerController controller, AppSettings settings) async {
  await controller.setPlaybackSpeed(settings.videoSpeed);
  await controller.setVolume(settings.videoMuted ? 0 : 1);
}

/// Moves [controller] by [offset]; seekTo clamps to the video's own range.
Future<void> seekBy(VideoPlayerController controller, Duration offset) =>
    controller.seekTo(controller.value.position + offset);

/// Tap to play/pause, double-tap a side to skip 10 s, hold for 2×.
///
/// Must sit beneath any buttons rather than wrap them: as an ancestor, its
/// double-tap and long-press recognizers would delay or swallow button taps.
class VideoGestureSurface extends ConsumerStatefulWidget {
  final VideoPlayerController? controller;
  final Widget child;

  const VideoGestureSurface({super.key, required this.controller, required this.child});

  @override
  ConsumerState<VideoGestureSurface> createState() => _VideoGestureSurfaceState();
}

class _VideoGestureSurfaceState extends ConsumerState<VideoGestureSurface> {
  Widget? _flash;
  Timer? _flashTimer;
  bool _holding = false;
  bool _pauseAfterHold = false;
  bool _doubleTapForward = true;

  VideoPlayerController? get _ready {
    final controller = widget.controller;
    return controller != null && controller.value.isInitialized ? controller : null;
  }

  @override
  void dispose() {
    _flashTimer?.cancel();
    super.dispose();
  }

  void _showFlash(Widget flash) {
    _flashTimer?.cancel();
    setState(() => _flash = flash);
    _flashTimer = Timer(const Duration(milliseconds: 500), () => setState(() => _flash = null));
  }

  void _onTap() {
    final controller = _ready;
    if (controller == null) return;
    final play = !controller.value.isPlaying;
    play ? controller.play() : controller.pause();
    _showFlash(Icon(
      play ? Icons.play_arrow : Icons.pause,
      color: AppColors.bone.withValues(alpha: 0.85),
      size: 72,
      shadows: const [Shadow(color: Colors.black54, blurRadius: 16)],
    ));
  }

  void _onDoubleTap() {
    final controller = _ready;
    if (controller == null) return;
    seekBy(controller, _doubleTapForward ? kSeekStep : -kSeekStep);
    _showFlash(_Chip(_doubleTapForward ? '+10 s' : '−10 s'));
  }

  void _startHold() {
    final controller = _ready;
    if (controller == null || _holding) return;
    HapticFeedback.selectionClick();
    setState(() => _holding = true);
    _pauseAfterHold = !controller.value.isPlaying;
    controller.setPlaybackSpeed(kHoldSpeed);
    if (_pauseAfterHold) controller.play();
  }

  void _endHold() {
    if (!_holding) return;
    setState(() => _holding = false);
    final controller = _ready;
    if (controller == null) return;
    if (_pauseAfterHold) controller.pause();
    controller.setPlaybackSpeed(
      (ref.read(settingsProvider).value ?? const AppSettings()).videoSpeed,
    );
  }

  @override
  Widget build(BuildContext context) {
    // The Listener also ends a hold the system cancels (a call, the app
    // switcher), which the long-press recognizer doesn't report as an end.
    return Listener(
      onPointerUp: (_) => _endHold(),
      onPointerCancel: (_) => _endHold(),
      child: Semantics(
        label: 'Play or pause video',
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _onTap,
          onDoubleTapDown: (details) => _doubleTapForward =
              details.localPosition.dx >= (context.size?.width ?? 0) / 2,
          onDoubleTap: _onDoubleTap,
          onLongPressStart: (_) => _startHold(),
          onLongPressEnd: (_) => _endHold(),
          child: Stack(
            fit: StackFit.expand,
            children: [
              widget.child,
              if (_holding)
                Align(
                  alignment: const Alignment(0, -0.9),
                  child: _Chip(formatSpeed(kHoldSpeed)),
                )
              else if (_flash != null)
                Align(
                  alignment: _flash is _Chip
                      ? Alignment(_doubleTapForward ? 0.6 : -0.6, 0)
                      : Alignment.center,
                  child: _flash,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Text on live video, so it brings its own dark ground for contrast.
class _Chip extends StatelessWidget {
  final String text;
  const _Chip(this.text);

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.rebate.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(text, style: AppTextStyles.display(size: 24)),
        ),
      );
}

/// `position / duration`, live while the video plays.
class VideoTimeLabel extends StatelessWidget {
  final VideoPlayerController? controller;

  /// Shown until the controller knows the real duration.
  final Duration fallbackDuration;

  const VideoTimeLabel({super.key, required this.controller, required this.fallbackDuration});

  @override
  Widget build(BuildContext context) => _VideoValueBuilder(
        controller: controller,
        builder: (context, value) => Text(
          '${formatDuration(value.position)} / '
          '${formatDuration(value.isInitialized ? value.duration : fallbackDuration)}',
          style: AppTextStyles.edge(size: 13, color: AppColors.bone),
        ),
      );
}

/// Seek bar over a row of skip, speed and mute buttons.
class VideoPlaybackControls extends ConsumerWidget {
  final VideoPlayerController? controller;
  const VideoPlaybackControls({super.key, required this.controller});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    final notifier = ref.read(settingsProvider.notifier);
    final controller = this.controller;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SeekBar(controller: controller),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              tooltip: 'Back 10 seconds',
              onPressed: controller == null ? null : () => seekBy(controller, -kSeekStep),
              icon: const Icon(Icons.replay_10),
            ),
            Semantics(
              label: 'Playback speed',
              child: TextButton(
                key: const Key('video-speed'),
                onPressed: () {
                  final next = kVideoSpeeds.indexOf(settings.videoSpeed) + 1;
                  notifier.setVideoSpeed(kVideoSpeeds[next % kVideoSpeeds.length]);
                },
                child: Text(formatSpeed(settings.videoSpeed)),
              ),
            ),
            IconButton(
              tooltip: settings.videoMuted ? 'Unmute' : 'Mute',
              onPressed: () => notifier.setVideoMuted(!settings.videoMuted),
              icon: Icon(settings.videoMuted ? Icons.volume_off : Icons.volume_up),
            ),
            IconButton(
              tooltip: 'Forward 10 seconds',
              onPressed: controller == null ? null : () => seekBy(controller, kSeekStep),
              icon: const Icon(Icons.forward_10),
            ),
          ],
        ),
      ],
    );
  }
}

class _SeekBar extends StatefulWidget {
  final VideoPlayerController? controller;
  const _SeekBar({required this.controller});

  @override
  State<_SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<_SeekBar> {
  /// Where the thumb is while dragging; null when it follows playback.
  double? _dragMs;
  bool _resumeAfterDrag = false;
  Timer? _throttle;

  @override
  void dispose() {
    _throttle?.cancel();
    super.dispose();
  }

  void _onStart(double ms) {
    final controller = widget.controller!;
    _resumeAfterDrag = controller.value.isPlaying;
    controller.pause();
    setState(() => _dragMs = ms);
  }

  void _onChanged(double ms) {
    setState(() => _dragMs = ms);
    // Preview frames while dragging without a seek for every pointer move;
    // _onEnd always lands on the exact final spot.
    if (_throttle?.isActive ?? false) return;
    _throttle = Timer(const Duration(milliseconds: 100), () {});
    widget.controller!.seekTo(Duration(milliseconds: ms.round()));
  }

  Future<void> _onEnd(double ms) async {
    _throttle?.cancel();
    final controller = widget.controller!;
    final target = Duration(milliseconds: ms.round());
    await controller.seekTo(target);
    if (!mounted) return;
    setState(() => _dragMs = null);
    // play() at the very end would restart the video from the beginning.
    if (_resumeAfterDrag && target.inMilliseconds < controller.value.duration.inMilliseconds) {
      await controller.play();
    }
  }

  @override
  Widget build(BuildContext context) => _VideoValueBuilder(
        controller: widget.controller,
        builder: (context, value) {
          final max = value.duration.inMilliseconds.toDouble();
          final enabled = value.isInitialized && max > 0;
          final position = (_dragMs ?? value.position.inMilliseconds.toDouble())
              .clamp(0.0, enabled ? max : 0.0);
          return SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              activeTrackColor: AppColors.bone,
              inactiveTrackColor: const Color(0x55EDEAE2),
              disabledActiveTrackColor: const Color(0x33EDEAE2),
              disabledInactiveTrackColor: const Color(0x33EDEAE2),
              thumbColor: AppColors.bone,
              overlayColor: const Color(0x33EDEAE2),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7, disabledThumbRadius: 0),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
              padding: EdgeInsets.zero,
            ),
            child: SizedBox(
              height: 48,
              child: Slider(
                value: position,
                max: enabled ? max : 1,
                semanticFormatterCallback: (ms) =>
                    formatDuration(Duration(milliseconds: ms.round())),
                onChangeStart: enabled ? _onStart : null,
                onChanged: enabled ? _onChanged : null,
                onChangeEnd: enabled ? _onEnd : null,
              ),
            ),
          );
        },
      );
}

class _VideoValueBuilder extends StatelessWidget {
  final VideoPlayerController? controller;
  final Widget Function(BuildContext, VideoPlayerValue) builder;
  const _VideoValueBuilder({required this.controller, required this.builder});

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller == null) return builder(context, const VideoPlayerValue.uninitialized());
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) => builder(context, value),
    );
  }
}
