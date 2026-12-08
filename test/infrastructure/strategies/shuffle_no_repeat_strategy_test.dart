import 'dart:io';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_photo_frame/domain/models/photo_entry.dart';
import 'package:open_photo_frame/infrastructure/strategies/shuffle_no_repeat_strategy.dart';

List<PhotoEntry> createPhotos(int count) => List.generate(
      count,
      (i) => PhotoEntry(
        file: File('/fake/photo_$i.jpg'),
        date: DateTime(2024, 1, 1).add(Duration(days: i)),
        sizeBytes: 1024,
      ),
    );

void main() {
  group('ShuffleNoRepeatStrategy', () {
    late ShuffleNoRepeatStrategy strategy;

    setUp(() {
      strategy = ShuffleNoRepeatStrategy(random: Random(42));
    });

    test('returns null when no photos are available', () {
      expect(strategy.nextPhoto([]), isNull);
    });

    test('shows every photo exactly once per round', () {
      final photos = createPhotos(20);
      for (var round = 0; round < 5; round++) {
        final shown = <String>[];
        for (var i = 0; i < photos.length; i++) {
          shown.add(strategy.nextPhoto(photos)!.file.path);
        }
        expect(shown.toSet().length, photos.length,
            reason: 'round $round repeated a photo');
      }
    });

    test('never shows the same photo twice in a row across rounds', () {
      final photos = createPhotos(3);
      String? previous;
      for (var i = 0; i < 300; i++) {
        final path = strategy.nextPhoto(photos)!.file.path;
        expect(path, isNot(previous));
        previous = path;
      }
    });

    test('works with a single photo', () {
      final photos = createPhotos(1);
      expect(strategy.nextPhoto(photos), equals(photos.first));
      expect(strategy.nextPhoto(photos), equals(photos.first));
    });

    test('photos added mid-round show up within the same round', () {
      final photos = createPhotos(5);
      final shown = <String>[];
      for (var i = 0; i < 2; i++) {
        shown.add(strategy.nextPhoto(photos)!.file.path);
      }
      final withNew = [
        ...photos,
        PhotoEntry(
          file: File('/fake/new.jpg'),
          date: DateTime.now(),
          sizeBytes: 1,
        ),
      ];
      for (var i = 0; i < 4; i++) {
        shown.add(strategy.nextPhoto(withNew)!.file.path);
      }
      expect(shown.toSet().length, 6);
      expect(shown, contains('/fake/new.jpg'));
    });

    test('removed photos are never returned', () {
      final photos = createPhotos(10);
      strategy.nextPhoto(photos);
      final remaining = photos.sublist(5);
      final allowed = remaining.map((p) => p.file.path).toSet();
      for (var i = 0; i < 30; i++) {
        expect(allowed, contains(strategy.nextPhoto(remaining)!.file.path));
      }
    });
  });
}
