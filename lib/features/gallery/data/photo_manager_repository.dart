import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:photo_manager/photo_manager.dart';
import '../domain/media_repository.dart';
import '../domain/media_item.dart';
import '../domain/media_page.dart';
import '../domain/sort_order.dart';
import '../domain/delete_result.dart';
import 'thumbnail_cache.dart';

MediaItem mapAssetToMediaItem(AssetEntity asset, {int sizeBytes = 0}) => MediaItem(
      id: asset.id,
      dateTaken: asset.createDateTime,
      // photo_manager has no size field; [_mapWithSize] fills it from a stat.
      sizeBytes: sizeBytes,
      width: asset.width,
      height: asset.height,
      type: asset.type == AssetType.video ? MediaType.video : MediaType.photo,
      // asset.duration is seconds; 0 for photos.
      durationMs: asset.duration * 1000,
    );

/// Maps [asset] with its real on-disk size. On Android `asset.file` resolves
/// to the MediaStore path, so this is a stat, not a copy. A size that can't
/// be read stays 0 and the UI hides it rather than showing "0 B".
Future<MediaItem> _mapWithSize(AssetEntity asset) async {
  var size = 0;
  try {
    final file = await asset.file;
    if (file != null) size = await file.length();
  } catch (_) {}
  return mapAssetToMediaItem(asset, sizeBytes: size);
}

Future<List<MediaItem>> _mapAllWithSize(List<AssetEntity> assets) =>
    Future.wait(assets.map(_mapWithSize));

String _extensionForMimeType(String? mimeType) {
  switch (mimeType) {
    case 'image/png':
      return 'png';
    case 'image/heic':
      return 'heic';
    case 'image/heif':
      return 'heif';
    case 'image/gif':
      return 'gif';
    case 'image/webp':
      return 'webp';
    case 'image/jpeg':
    default:
      return 'jpg';
  }
}

DeleteResult mapDeleteIdsToResult({
  required List<String> requestedIds,
  required List<String> deletedIds,
}) {
  final deletedSet = deletedIds.toSet();
  return DeleteResult(
    deletedIds: requestedIds.where(deletedSet.contains).toList(),
    failedIds: requestedIds.where((id) => !deletedSet.contains(id)).toList(),
  );
}

/// Builds the native query ordering for [sort].
///
/// The ordering has to be pushed down into the MediaStore / PHFetch query
/// itself: reversing a fetched page client-side would only reverse the newest
/// 60 assets among themselves, never reaching the genuinely oldest ones.
///
/// [SortOrder.random] has no native equivalent, so it uses the same
/// underlying order as [SortOrder.newestFirst] for the base fetch — the
/// actual randomization happens client-side in [PhotoManagerRepository.getShuffledAssets].
FilterOptionGroup filterOptionGroupForSort(SortOrder sort) => FilterOptionGroup(
      orders: [
        OrderOption(
          type: OrderOptionType.createDate,
          asc: sort == SortOrder.oldestFirst,
        ),
      ],
    );

/// The query filter for [sort]. [FilterOptionGroup] can only order by date, so
/// [SortOrder.largestFirst] orders on MediaStore's own size column instead;
/// the id breaks ties so paging never repeats or drops equal-sized items.
PMFilter filterForSort(SortOrder sort) => sort == SortOrder.largestFirst
    ? CustomFilter.sql(
        where: '',
        orderBy: const [OrderByItem.desc('_size'), OrderByItem.desc('_id')],
      )
    : filterOptionGroupForSort(sort);

class PhotoManagerRepository implements MediaRepository {
  final ThumbnailCache _thumbnailCache = ThumbnailCache();
  final Map<(SortOrder, RequestType, String?), AssetPathEntity> _pathByKey = {};

  /// Resolves the album to read from for [type].
  ///
  /// When [albumName] is null, or no album matching it exists for this
  /// [type] (e.g. an album with photos but no videos, selected while using
  /// the video cleaner), falls back to the device's synthetic "all" album —
  /// the picker surfaces per-type asset counts so users can see up front
  /// when a pick won't apply to a given type.
  ///
  /// Returns null when the device has no media of [type] at all: Android
  /// reports no "all" album then, and that is an empty library, not an error.
  Future<AssetPathEntity?> _getAllMediaPath(
    SortOrder sort,
    RequestType type,
    String? albumName,
  ) async {
    final key = (sort, type, albumName);
    final cached = _pathByKey[key];
    if (cached != null) return cached;

    final filterOption = filterForSort(sort);

    if (albumName != null) {
      final paths = await PhotoManager.getAssetPathList(
        type: type,
        onlyAll: false,
        filterOption: filterOption,
      );
      for (final path in paths) {
        if (path.name == albumName) {
          _pathByKey[key] = path;
          return path;
        }
      }
      // No matching album for this type — fall through to "all".
    }

    final paths = await PhotoManager.getAssetPathList(
      type: type,
      onlyAll: true,
      filterOption: filterOption,
    );
    if (paths.isEmpty) return null;
    _pathByKey[key] = paths.first;
    return paths.first;
  }

  final Map<(RequestType, String?), List<AssetEntity>> _shuffledByKey = {};

  /// photo_manager has no native random ordering and no batch by-id fetch,
  /// so a true (non-chunky) random order means fetching the whole album
  /// once and shuffling client-side, then paging by slicing that fixed list.
  ///
  /// Re-shuffled whenever [page] is 0 — which only happens once per queue
  /// notifier's build(), i.e. once per screen visit — so re-entering a
  /// cleaner gets a fresh order, while pages within one visit stay
  /// consistent (no skipped/duplicated items).
  Future<List<AssetEntity>> _getShuffledAssets({
    required RequestType type,
    required String? albumName,
    required int page,
  }) async {
    final key = (type, albumName);
    if (page == 0) {
      final path = await _getAllMediaPath(SortOrder.random, type, albumName);
      if (path == null) return _shuffledByKey[key] = const <AssetEntity>[];
      final total = await path.assetCountAsync;
      final assets = await path.getAssetListRange(start: 0, end: total);
      final shuffled = List.of(assets)..shuffle(Random());
      _shuffledByKey[key] = shuffled;
      return shuffled;
    }
    return _shuffledByKey[key] ?? await _getShuffledAssets(type: type, albumName: albumName, page: 0);
  }

  Future<MediaPage> _getMediaPage({
    required int page,
    required int pageSize,
    required SortOrder sort,
    required RequestType type,
    String? albumName,
  }) async {
    if (sort == SortOrder.random) {
      final assets = await _getShuffledAssets(type: type, albumName: albumName, page: page);
      final start = page * pageSize;
      final end = (start + pageSize).clamp(0, assets.length);
      final slice = start < assets.length ? assets.sublist(start, end) : const <AssetEntity>[];
      return MediaPage(items: await _mapAllWithSize(slice), hasMore: end < assets.length);
    }

    final path = await _getAllMediaPath(sort, type, albumName);
    if (path == null) return MediaPage(items: [], hasMore: false);
    final total = await path.assetCountAsync;
    final assets = await path.getAssetListPaged(page: page, size: pageSize);

    final items = await _mapAllWithSize(assets);

    final loadedSoFar = (page + 1) * pageSize;
    return MediaPage(items: items, hasMore: loadedSoFar < total);
  }

  @override
  Future<MediaPage> getMedia({
    required int page,
    required int pageSize,
    required SortOrder sort,
    String? albumName,
  }) =>
      _getMediaPage(
        page: page,
        pageSize: pageSize,
        sort: sort,
        type: RequestType.image,
        albumName: albumName,
      );

  @override
  Future<MediaPage> getVideoMedia({
    required int page,
    required int pageSize,
    required SortOrder sort,
    String? albumName,
  }) =>
      _getMediaPage(
        page: page,
        pageSize: pageSize,
        sort: sort,
        type: RequestType.video,
        albumName: albumName,
      );

  @override
  Future<File?> getVideoFile(MediaItem item) async {
    final asset = await AssetEntity.fromId(item.id);
    return asset?.file;
  }

  @override
  Future<File?> getShareableFile(MediaItem item) async {
    if (item.type == MediaType.video) return getVideoFile(item);

    final asset = await AssetEntity.fromId(item.id);
    if (asset == null) return null;
    final bytes = await asset.originBytes;
    if (bytes == null) return null;

    final mimeType = await asset.mimeTypeAsync;
    final dir = await Directory.systemTemp.createTemp('sweeper_share_');
    final file = File('${dir.path}/${item.id}.${_extensionForMimeType(mimeType)}');
    await file.writeAsBytes(bytes);
    return file;
  }

  @override
  Future<Uint8List?> getThumbnail(MediaItem item, {int size = 300}) async {
    // Keyed by size too: the swipe card asks for a large render and the
    // review grid a small one, and neither should be served the other's.
    final key = '${item.id}@$size';
    final cached = _thumbnailCache.get(key);
    if (cached != null) return cached;

    final asset = await AssetEntity.fromId(item.id);
    if (asset == null) return null;
    final bytes = await asset.thumbnailDataWithSize(ThumbnailSize.square(size));
    if (bytes != null) _thumbnailCache.put(key, bytes);
    return bytes;
  }

  @override
  Future<Uint8List?> getOriginalBytes(MediaItem item) async {
    final asset = await AssetEntity.fromId(item.id);
    if (asset == null) return null;
    return asset.originBytes;
  }

  @override
  Future<DeleteResult> deleteMedia(List<MediaItem> items) async {
    final ids = items.map((i) => i.id).toList();
    final deletedIds = await PhotoManager.editor.deleteWithIds(ids);
    return mapDeleteIdsToResult(requestedIds: ids, deletedIds: deletedIds);
  }
}
