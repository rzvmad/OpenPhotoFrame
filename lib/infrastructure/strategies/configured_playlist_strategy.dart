import '../../domain/interfaces/config_provider.dart';
import '../../domain/interfaces/playlist_strategy.dart';
import '../../domain/models/photo_entry.dart';
import 'sequential_strategy.dart';
import 'shuffle_no_repeat_strategy.dart';
import 'weighted_freshness_strategy.dart';

/// Playlist modes selectable in the settings (stored as `playlist_mode`).
class PlaylistMode {
  PlaylistMode._();

  /// Weighted random, newer photos shown more often (the original behaviour).
  static const smart = 'smart';

  /// Random order, every photo once per round before any photo repeats.
  static const shuffleNoRepeat = 'shuffleNoRepeat';

  /// Fixed order by file date, wrapping around at the end.
  static const sequential = 'sequential';

  static const all = [smart, shuffleNoRepeat, sequential];
}

/// Delegates to the strategy selected in the config. The mode is read on every
/// call, so changing it in the settings takes effect on the next photo. Each
/// strategy keeps its own state, so switching back and forth is harmless.
class ConfiguredPlaylistStrategy implements PlaylistStrategy {
  ConfiguredPlaylistStrategy({
    required ConfigProvider config,
    PlaylistStrategy? smart,
    PlaylistStrategy? shuffleNoRepeat,
    PlaylistStrategy? sequential,
  })  : _config = config,
        _smart = smart ?? WeightedFreshnessStrategy(),
        _shuffleNoRepeat = shuffleNoRepeat ?? ShuffleNoRepeatStrategy(),
        _sequential = sequential ?? SequentialStrategy();

  final ConfigProvider _config;
  final PlaylistStrategy _smart;
  final PlaylistStrategy _shuffleNoRepeat;
  final PlaylistStrategy _sequential;

  PlaylistStrategy get _active {
    switch (_config.playlistMode) {
      case PlaylistMode.shuffleNoRepeat:
        return _shuffleNoRepeat;
      case PlaylistMode.sequential:
        return _sequential;
      case PlaylistMode.smart:
      default:
        return _smart;
    }
  }

  @override
  String get id => _active.id;

  @override
  String get name => _active.name;

  @override
  PhotoEntry? nextPhoto(List<PhotoEntry> availablePhotos) =>
      _active.nextPhoto(availablePhotos);
}
