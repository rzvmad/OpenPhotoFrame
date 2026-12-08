import '../../domain/interfaces/playlist_strategy.dart';
import '../../domain/models/photo_entry.dart';

/// Plays photos in a fixed order (oldest file date first, ties broken by file
/// path) and wraps around to the first photo after the last one.
///
/// The position is remembered as "the last photo shown", not as an index, so
/// photos being added or removed while the slideshow runs never cause a photo
/// to be skipped or repeated.
class SequentialStrategy implements PlaylistStrategy {
  DateTime? _lastDate;
  String? _lastPath;

  @override
  String get id => 'sequential';

  @override
  String get name => 'In order';

  static int _compare(DateTime dateA, String pathA, DateTime dateB, String pathB) {
    final byDate = dateA.compareTo(dateB);
    return byDate != 0 ? byDate : pathA.compareTo(pathB);
  }

  @override
  PhotoEntry? nextPhoto(List<PhotoEntry> availablePhotos) {
    if (availablePhotos.isEmpty) return null;

    final sorted = List<PhotoEntry>.of(availablePhotos)
      ..sort((a, b) => _compare(a.date, a.file.path, b.date, b.file.path));

    PhotoEntry next = sorted.first; // wrap-around default
    final lastDate = _lastDate;
    final lastPath = _lastPath;
    if (lastDate != null && lastPath != null) {
      for (final photo in sorted) {
        if (_compare(photo.date, photo.file.path, lastDate, lastPath) > 0) {
          next = photo;
          break;
        }
      }
    }

    _lastDate = next.date;
    _lastPath = next.file.path;
    next.lastShown = DateTime.now();
    return next;
  }
}
