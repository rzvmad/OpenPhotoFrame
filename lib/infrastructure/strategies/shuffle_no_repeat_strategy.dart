import 'dart:math';
import '../../domain/interfaces/playlist_strategy.dart';
import '../../domain/models/photo_entry.dart';

/// Plays every photo exactly once in random order ("shuffled deck"), then
/// reshuffles and starts the next round.
///
/// - No photo is shown twice before all others have been shown once.
/// - Photos that are added while a round is running are inserted at a random
///   position in the remaining deck, so they show up within the current round.
/// - Photos that disappear (deleted/synced away) are dropped from the deck.
/// - At the start of a new round the first photo is never the one that was
///   shown last, so there is no back-to-back repeat across rounds.
class ShuffleNoRepeatStrategy implements PlaylistStrategy {
  ShuffleNoRepeatStrategy({Random? random}) : _random = random ?? Random();

  final Random _random;

  /// Remaining photo paths of the current round (next photo is at index 0).
  final List<String> _deck = [];

  /// Paths that are part of the current round (in the deck or already shown).
  final Set<String> _knownInRound = {};

  String? _lastShownPath;

  @override
  String get id => 'shuffle_no_repeat';

  @override
  String get name => 'Shuffle (no repeats)';

  @override
  PhotoEntry? nextPhoto(List<PhotoEntry> availablePhotos) {
    if (availablePhotos.isEmpty) {
      _deck.clear();
      _knownInRound.clear();
      return null;
    }

    final byPath = <String, PhotoEntry>{
      for (final photo in availablePhotos) photo.file.path: photo,
    };

    // Drop photos that no longer exist.
    _deck.removeWhere((path) => !byPath.containsKey(path));
    _knownInRound.removeWhere((path) => !byPath.containsKey(path));

    // Add photos that appeared since the round started at random positions.
    for (final path in byPath.keys) {
      if (_knownInRound.add(path)) {
        _deck.insert(_random.nextInt(_deck.length + 1), path);
      }
    }

    // Round finished: reshuffle everything.
    if (_deck.isEmpty) {
      _deck.addAll(byPath.keys);
      _deck.shuffle(_random);
      _knownInRound
        ..clear()
        ..addAll(_deck);

      // Avoid showing the same photo twice in a row across rounds.
      if (_deck.length > 1 && _deck.first == _lastShownPath) {
        final swapWith = 1 + _random.nextInt(_deck.length - 1);
        final tmp = _deck[0];
        _deck[0] = _deck[swapWith];
        _deck[swapWith] = tmp;
      }
    }

    final path = _deck.removeAt(0);
    _lastShownPath = path;
    final photo = byPath[path]!;
    photo.lastShown = DateTime.now();
    return photo;
  }
}
