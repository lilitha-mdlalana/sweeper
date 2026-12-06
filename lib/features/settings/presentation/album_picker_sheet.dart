import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../gallery/presentation/album_providers.dart';
import 'settings_providers.dart';

Future<void> showAlbumPickerSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
    builder: (_) => const _AlbumPickerSheet(),
  );
}

class _AlbumPickerSheet extends ConsumerWidget {
  const _AlbumPickerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albumsAsync = ref.watch(albumListProvider);
    final selected = ref.watch(settingsProvider).value?.selectedAlbumName;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Clean which album?', style: AppTextStyles.display(size: 28)),
              ),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  _AlbumRow(
                    label: 'All photos & videos',
                    subtitle: null,
                    selected: selected == null,
                    onTap: () {
                      ref.read(settingsProvider.notifier).setSelectedAlbum(null);
                      Navigator.of(context).pop();
                    },
                  ),
                  const Divider(),
                  switch (albumsAsync) {
                    AsyncData(:final value) => Column(
                        children: [
                          for (final album in value) ...[
                            _AlbumRow(
                              label: album.name,
                              subtitle: '${album.assetCount} items',
                              selected: selected == album.name,
                              onTap: () {
                                ref.read(settingsProvider.notifier).setSelectedAlbum(album.name);
                                Navigator.of(context).pop();
                              },
                            ),
                            const Divider(),
                          ],
                        ],
                      ),
                    AsyncError() => const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('Could not load albums.'),
                      ),
                    _ => const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                  },
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlbumRow extends StatelessWidget {
  final String label;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _AlbumRow({
    required this.label,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => ListTile(
        selected: selected,
        selectedColor: AppColors.bone,
        selectedTileColor: AppColors.raised,
        title: Text(label),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing: selected ? const Icon(Icons.check, color: AppColors.bone) : null,
        onTap: onTap,
      );
}
