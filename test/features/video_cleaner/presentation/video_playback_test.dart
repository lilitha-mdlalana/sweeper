import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sweeper/core/theme/app_theme.dart';
import 'package:sweeper/features/deletion/presentation/deletion_providers.dart';
import 'package:sweeper/features/deletion/presentation/media_preview_screen.dart';
import 'package:sweeper/features/gallery/domain/delete_result.dart';
import 'package:sweeper/features/gallery/domain/media_item.dart';
import 'package:sweeper/features/gallery/domain/media_page.dart';
import 'package:sweeper/features/gallery/domain/media_repository.dart';
import 'package:sweeper/features/gallery/domain/sort_order.dart';
import 'package:sweeper/features/gallery/presentation/gallery_providers.dart';
import 'package:sweeper/features/video_cleaner/presentation/video_cleaner_screen.dart';
import 'package:sweeper/features/video_cleaner/presentation/video_playback_controls.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import '../../../helpers/fake_video_player_platform.dart';

class _PlayableRepository implements MediaRepository {
  final List<MediaItem> videos;
  final bool playable;
  _PlayableRepository(this.videos, {this.playable = true});

  @override
  Future<MediaPage> getMedia({required int page, required int pageSize, required SortOrder sort, String? albumName}) async =>
      MediaPage(items: [], hasMore: false);
  @override
  Future<MediaPage> getVideoMedia({required int page, required int pageSize, required SortOrder sort, String? albumName}) async =>
      MediaPage(items: page == 0 ? videos : [], hasMore: false);
  @override
  Future<Uint8List?> getThumbnail(MediaItem item, {int size = 300}) async => null;
  @override
  Future<Uint8List?> getOriginalBytes(MediaItem item) async => null;
  @override
  Future<File?> getVideoFile(MediaItem item) async => playable ? File('/fake/${item.id}.mp4') : null;
  @override
  Future<File?> getShareableFile(MediaItem item) async => null;
  @override
  Future<DeleteResult> deleteMedia(List<MediaItem> items) async =>
      DeleteResult(deletedIds: [], failedIds: []);
}

MediaItem _video(String id) => MediaItem(
      id: id,
      dateTaken: DateTime(2024, 1, 1),
      sizeBytes: 1288490188, // over the large-file threshold: the widest layout
      width: 100,
      height: 100,
      type: MediaType.video,
      durationMs: 60000,
    );

void main() {
  late FakeVideoPlayerPlatform player;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    player = FakeVideoPlayerPlatform();
    VideoPlayerPlatform.instance = player;
  });

  Future<ProviderContainer> pump(WidgetTester tester, Widget home, {bool playable = true}) async {
    // A small phone, where the controls are most likely to overflow.
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(overrides: [
      mediaRepositoryProvider
          .overrideWithValue(_PlayableRepository([_video('a'), _video('b')], playable: playable)),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(theme: AppTheme.dark, home: home),
    ));
    await tester.pumpAndSettle();
    return container;
  }

  Future<ProviderContainer> pumpCleaner(WidgetTester tester) =>
      pump(tester, VideoCleanerScreen(onReviewDeletions: () {}));

  final surface = find.byType(VideoGestureSurface);

  Future<void> doubleTapAt(WidgetTester tester, Offset at) async {
    await tester.tapAt(at);
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tapAt(at);
    await tester.pumpAndSettle(const Duration(milliseconds: 600));
  }

  testWidgets('the skip buttons move ten seconds and stop at the start', (tester) async {
    await pumpCleaner(tester);

    await tester.tap(find.byTooltip('Forward 10 seconds'));
    await tester.pumpAndSettle();
    expect(player.positions[0], const Duration(seconds: 10));
    expect(find.text('00:10 / 01:00'), findsOneWidget);

    await tester.tap(find.byTooltip('Back 10 seconds'));
    await tester.tap(find.byTooltip('Back 10 seconds'));
    await tester.pumpAndSettle();
    expect(player.positions[0], Duration.zero);
  });

  testWidgets('double-tapping a side skips that way and keeps playing', (tester) async {
    await pumpCleaner(tester);
    final box = tester.getRect(surface);

    await doubleTapAt(tester, box.topLeft + Offset(box.width * 0.8, 150));
    await doubleTapAt(tester, box.topLeft + Offset(box.width * 0.8, 150));
    expect(player.positions[0], const Duration(seconds: 20));

    await doubleTapAt(tester, box.topLeft + Offset(box.width * 0.2, 150));
    expect(player.positions[0], const Duration(seconds: 10));
    expect(player.playing, {0});
  });

  testWidgets('a single tap still pauses', (tester) async {
    await pumpCleaner(tester);
    await tester.tapAt(tester.getRect(surface).topCenter + const Offset(0, 150));
    await tester.pumpAndSettle(const Duration(milliseconds: 600));
    expect(player.playing, isEmpty);
  });

  testWidgets('dragging the seek bar left seeks and never marks for deletion', (tester) async {
    final container = await pumpCleaner(tester);
    final bar = tester.getRect(find.byType(Slider));

    final drag = await tester.startGesture(bar.centerRight - const Offset(20, 0));
    await drag.moveBy(const Offset(-60, 0));
    await tester.pump();
    expect(player.playing, isEmpty, reason: 'paused while scrubbing');
    await drag.moveTo(bar.center);
    await tester.pump();
    await drag.up();
    await tester.pumpAndSettle();

    expect(player.positions[0]!.inSeconds, closeTo(30, 2));
    expect(player.playing, {0});
    expect(container.read(deletionQueueProvider).isEmpty, isTrue);
  });

  testWidgets('dragging to the very end stays there instead of restarting', (tester) async {
    await pumpCleaner(tester);
    final bar = tester.getRect(find.byType(Slider));
    await tester.dragFrom(bar.center, Offset(bar.width, 0));
    await tester.pumpAndSettle();
    expect(player.positions[0], const Duration(minutes: 1));
    expect(player.playing, isEmpty);
  });

  testWidgets('swiping the video left still marks it for deletion', (tester) async {
    final container = await pumpCleaner(tester);
    await tester.dragFrom(
      tester.getRect(surface).topCenter + const Offset(80, 150),
      const Offset(-200, 0),
    );
    await tester.pumpAndSettle();
    expect(container.read(deletionQueueProvider).items.map((i) => i.id), ['a']);
  });

  testWidgets('speed and mute carry over to the next video', (tester) async {
    await pumpCleaner(tester);
    await tester.tap(find.byKey(const Key('video-speed')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Mute'));
    await tester.pumpAndSettle();
    expect(player.speeds[0], 1.5);
    expect(player.volumes[0], 0);

    await tester.tap(find.text('Keep'));
    await tester.pumpAndSettle();
    expect(player.playing, {1});
    expect(player.speeds[1], 1.5);
    expect(player.volumes[1], 0);
  });

  testWidgets('holding plays at 2x, then returns to the chosen speed', (tester) async {
    await pumpCleaner(tester);
    final hold = await tester.startGesture(tester.getRect(surface).topCenter + const Offset(0, 150));
    await tester.pump(const Duration(milliseconds: 700));
    expect(player.speeds[0], 2);
    expect(find.text('2×'), findsOneWidget);
    await hold.up();
    await tester.pumpAndSettle();
    expect(player.speeds[0], 1);
    expect(player.playing, {0});
  });

  testWidgets('a hold the system cancels does not leave the video at 2x', (tester) async {
    await pumpCleaner(tester);
    final hold = await tester.startGesture(tester.getRect(surface).topCenter + const Offset(0, 150));
    await tester.pump(const Duration(milliseconds: 700));
    await hold.cancel();
    await tester.pumpAndSettle();
    expect(player.speeds[0], 1);
  });

  testWidgets('the undo snackbar leaves every control uncovered', (tester) async {
    await pumpCleaner(tester);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    final snack = tester.getRect(find.text('Video marked for deletion'));
    expect(snack.bottom, lessThan(tester.getRect(find.text('Keep')).top));
  });

  testWidgets('Review plays a video and frees the player on leaving', (tester) async {
    await pump(tester, MediaPreviewScreen(item: _video('a')));
    expect(player.playing, {0});
    await tester.tap(find.byTooltip('Forward 10 seconds'));
    await tester.pumpAndSettle();
    expect(player.positions[0], const Duration(seconds: 10));

    await tester.pumpWidget(const SizedBox());
    // Closing the player's event stream completes outside the fake clock.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    expect(player.disposed, {0});
  });

  testWidgets('Review says so when a video cannot be played', (tester) async {
    await pump(tester, MediaPreviewScreen(item: _video('a')), playable: false);
    expect(find.text('Could not play this video.'), findsOneWidget);
  });
}
