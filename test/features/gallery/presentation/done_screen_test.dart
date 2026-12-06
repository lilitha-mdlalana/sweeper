import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sweeper/features/gallery/domain/media_item.dart';
import 'package:sweeper/features/gallery/presentation/done_screen.dart';

void main() {
  testWidgets('DoneScreen shows totals and wires both buttons', (tester) async {
    var reviewTapped = false;
    var startAgainTapped = false;

    await tester.pumpWidget(MaterialApp(
      home: DoneScreen(
        totalReviewed: 428,
        totalMarkedForDeletion: 87,
        onReviewDeletions: () => reviewTapped = true,
        onStartAgain: () => startAgainTapped = true,
      ),
    ));

    expect(find.textContaining('428'), findsWidgets);
    expect(find.textContaining('87'), findsWidgets);

    await tester.tap(find.text('Review deletions'));
    expect(reviewTapped, isTrue);

    await tester.tap(find.text('Start again'));
    expect(startAgainTapped, isTrue);
  });

  testWidgets('DoneScreen lays the marked frames out as the cull, with the space they free', (tester) async {
    final rejects = [
      for (var i = 0; i < 10; i++)
        MediaItem(id: '$i', dateTaken: DateTime(2024, 1, 1), sizeBytes: 1, width: 1, height: 1),
    ];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: DoneScreen(
          totalReviewed: 20,
          totalMarkedForDeletion: 10,
          bytesToReclaim: 3 * 1024 * 1024,
          rejects: rejects,
          thumbnailFor: (_) async => null,
          onReviewDeletions: () {},
          onStartAgain: () {},
        ),
      ),
    ));
    await tester.pump();

    expect(find.text('THE CULL'), findsOneWidget);
    expect(find.text('Space to reclaim'), findsOneWidget);
    // Eight frames fit; the last one carries the overflow.
    expect(find.text('▸ 8  +2'), findsOneWidget);
  });
}
