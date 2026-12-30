import '../../gallery/domain/sort_order.dart';

/// The speeds the video speed button steps through.
const List<double> kVideoSpeeds = [1, 1.5, 2, 3];

class AppSettings {
  final SortOrder sortOrder;
  final bool confirmBeforeDelete;
  final String? selectedAlbumName;
  final double videoSpeed;
  final bool videoMuted;

  const AppSettings({
    this.sortOrder = SortOrder.newestFirst,
    this.confirmBeforeDelete = true,
    this.selectedAlbumName,
    this.videoSpeed = 1,
    this.videoMuted = false,
  });

  AppSettings copyWith({
    SortOrder? sortOrder,
    bool? confirmBeforeDelete,
    String? selectedAlbumName,
    bool clearSelectedAlbumName = false,
    double? videoSpeed,
    bool? videoMuted,
  }) =>
      AppSettings(
        sortOrder: sortOrder ?? this.sortOrder,
        confirmBeforeDelete: confirmBeforeDelete ?? this.confirmBeforeDelete,
        selectedAlbumName:
            clearSelectedAlbumName ? null : (selectedAlbumName ?? this.selectedAlbumName),
        videoSpeed: videoSpeed ?? this.videoSpeed,
        videoMuted: videoMuted ?? this.videoMuted,
      );
}
