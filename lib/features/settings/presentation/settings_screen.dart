import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/grease_pencil_mark.dart';
import '../../gallery/domain/sort_order.dart';
import '../../gallery/domain/swipe_action.dart';
import 'settings_providers.dart';
import 'privacy_screen.dart';
import 'album_picker_sheet.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);
    final settings = settingsAsync.value;

    return Scaffold(
      key: const Key('settings-screen'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text('Settings', style: AppTextStyles.display(size: 44)),
            ),
            const SizedBox(height: 28),
            const _SectionLabel('What to clean'),
            _Group(
              children: [
                ListTile(
                  title: const Text('Album'),
                  subtitle: Text(
                    settings?.selectedAlbumName ?? 'All photos & videos',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showAlbumPickerSheet(context),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  // Its own node, so a screen reader doesn't read "Order" as
                  // part of the Album row above.
                  child: Semantics(
                    container: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Order',
                          style: AppTextStyles.body(
                            size: 16,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (settings != null)
                          SegmentedButton<SortOrder>(
                            showSelectedIcon: false,
                            // Four labels have to share a narrow phone's width.
                            style: SegmentedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                            ),
                            segments: const [
                              ButtonSegment(
                                value: SortOrder.newestFirst,
                                label: _OrderLabel('Newest'),
                              ),
                              ButtonSegment(
                                value: SortOrder.oldestFirst,
                                label: _OrderLabel('Oldest'),
                              ),
                              ButtonSegment(
                                value: SortOrder.random,
                                label: _OrderLabel('Random'),
                              ),
                              ButtonSegment(
                                value: SortOrder.largestFirst,
                                label: _OrderLabel('Largest'),
                              ),
                            ],
                            selected: {settings.sortOrder},
                            onSelectionChanged: (s) => ref
                                .read(settingsProvider.notifier)
                                .setSortOrder(s.first),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            const _SectionLabel('Deleting'),
            _Group(
              children: [
                MergeSemantics(
                  child: ListTile(
                    title: const Text('Confirm before deleting'),
                    subtitle: const Text(
                      'Ask once more before anything is removed for good',
                    ),
                    trailing: Switch(
                      value: settings?.confirmBeforeDelete ?? true,
                      onChanged: (value) => ref
                          .read(settingsProvider.notifier)
                          .setConfirmBeforeDelete(value),
                    ),
                    onTap: () => ref
                        .read(settingsProvider.notifier)
                        .setConfirmBeforeDelete(
                          !(settings?.confirmBeforeDelete ?? true),
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            const _SectionLabel('Gestures'),
            const _Group(
              children: [
                _GestureRow(
                  kind: SwipeAction.delete,
                  label: 'Mark to delete',
                  icon: Icons.west,
                ),
                Divider(),
                _GestureRow(
                  kind: SwipeAction.keep,
                  label: 'Keep',
                  icon: Icons.east,
                ),
                Divider(),
                _GestureRow(
                  kind: SwipeAction.favourite,
                  label: 'Favourite',
                  icon: Icons.north,
                ),
                Divider(),
                _GestureRow(
                  kind: SwipeAction.skip,
                  label: 'Skip for now',
                  icon: Icons.south,
                ),
              ],
            ),
            const SizedBox(height: 28),
            const _SectionLabel('Watching videos'),
            const _Group(
              children: [
                ListTile(
                  title: Text('Double-tap a side'),
                  subtitle: Text('Skip back or forward 10 seconds'),
                ),
                Divider(),
                ListTile(
                  title: Text('Hold'),
                  subtitle: Text('Play at 2× until you let go'),
                ),
              ],
            ),
            const SizedBox(height: 28),
            const _SectionLabel('About'),
            _Group(
              children: [
                ListTile(
                  title: const Text('Privacy'),
                  subtitle: const Text('Nothing leaves your phone'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PrivacyScreen()),
                  ),
                ),
                const Divider(),
                // No About destination exists, so no chevron: the row must not
                // promise navigation it doesn't have.
                const ListTile(
                  title: Text('About Sweep'),
                  subtitle: Text('A private gallery cleaner'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderLabel extends StatelessWidget {
  final String text;
  const _OrderLabel(this.text);
  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1));
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
    child: Semantics(
      header: true,
      child: Text(text.toUpperCase(), style: AppTextStyles.edge(size: 12)),
    ),
  );
}

class _Group extends StatelessWidget {
  final List<Widget> children;
  const _Group({required this.children});
  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.strip,
    borderRadius: BorderRadius.circular(16),
    clipBehavior: Clip.antiAlias,
    child: Column(children: children),
  );
}

class _GestureRow extends StatelessWidget {
  final SwipeAction kind;
  final String label;
  final IconData icon;
  const _GestureRow({
    required this.kind,
    required this.label,
    required this.icon,
  });

  String get _direction => switch (kind) {
    SwipeAction.delete => 'Swipe left',
    SwipeAction.keep => 'Swipe right',
    SwipeAction.favourite => 'Swipe up',
    SwipeAction.skip => 'Swipe down',
  };

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          GreasePencilMark(kind: kind, size: 30, strokeWidth: 3.5),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.body(size: 16, weight: FontWeight.w700),
            ),
          ),
          Icon(icon, size: 18, color: AppColors.boneMuted),
          const SizedBox(width: 8),
          Text(_direction, style: AppTextStyles.bodySecondary(size: 14)),
        ],
      ),
    ),
  );
}
