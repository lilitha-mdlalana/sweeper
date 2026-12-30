import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sweeper/features/settings/presentation/settings_providers.dart';
import 'package:sweeper/features/gallery/domain/sort_order.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('setSortOrder and setConfirmBeforeDelete update state and persist', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container.read(settingsProvider.notifier).setSortOrder(SortOrder.oldestFirst);
    expect(container.read(settingsProvider).value?.sortOrder, SortOrder.oldestFirst);

    await container.read(settingsProvider.notifier).setConfirmBeforeDelete(false);
    expect(container.read(settingsProvider).value?.confirmBeforeDelete, isFalse);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('sweep.sortOrder'), 'oldestFirst');
    expect(prefs.getBool('sweep.confirmBeforeDelete'), isFalse);
  });

  test('video speed and mute are remembered by the next session', () async {
    final first = ProviderContainer();
    addTearDown(first.dispose);
    await first.read(settingsProvider.notifier).setVideoSpeed(1.5);
    await first.read(settingsProvider.notifier).setVideoMuted(true);

    final second = ProviderContainer();
    addTearDown(second.dispose);
    final settings = await second.read(settingsProvider.future);
    expect(settings.videoSpeed, 1.5);
    expect(settings.videoMuted, isTrue);
  });

  test('a stored speed that is no longer offered falls back to normal', () async {
    SharedPreferences.setMockInitialValues({'sweep.videoSpeed': 7.0});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect((await container.read(settingsProvider.future)).videoSpeed, 1);
  });
}
