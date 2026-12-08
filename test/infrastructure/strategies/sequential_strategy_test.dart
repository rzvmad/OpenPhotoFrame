import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_photo_frame/domain/models/photo_entry.dart';
import 'package:open_photo_frame/infrastructure/strategies/sequential_strategy.dart';

PhotoEntry photo(String name, int day) => PhotoEntry(
      file: File('/fake/$name.jpg'),
      date: DateTime(2024, 1, day),
      sizeBytes: 1,
    );

void main() {
  group('SequentialStrategy', () {
    late SequentialStrategy strategy;

    setUp(() => strategy = SequentialStrategy());

    test('returns null when no photos are available', () {
      expect(strategy.nextPhoto([]), isNull);
    });

    test('plays oldest first and wraps around', () {
      final photos = [photo('c', 3), photo('a', 1), photo('b', 2)];
      final order = List.generate(
        7,
        (_) => strategy.nextPhoto(photos)!.file.path,
      );
      expect(order, [
        '/fake/a.jpg',
        '/fake/b.jpg',
        '/fake/c.jpg',
        '/fake/a.jpg',
        '/fake/b.jpg',
        '/fake/c.jpg',
        '/fake/a.jpg',
      ]);
    });

    test('breaks date ties by file path', () {
      final photos = [photo('b', 1), photo('a', 1)];
      expect(strategy.nextPhoto(photos)!.file.path, '/fake/a.jpg');
      expect(strategy.nextPhoto(photos)!.file.path, '/fake/b.jpg');
    });

    test('keeps its place when photos are added or removed', () {
      final a = photo('a', 1), b = photo('b', 2), c = photo('c', 3), d = photo('d', 4);
      expect(strategy.nextPhoto([a, b, c, d])!.file.path, '/fake/a.jpg');
      expect(strategy.nextPhoto([a, b, c, d])!.file.path, '/fake/b.jpg');
      // b (the one just shown) gets deleted; next must still be c, not a.
      expect(strategy.nextPhoto([a, c, d])!.file.path, '/fake/c.jpg');
      // A new photo that sorts after c is picked up in order (d before x).
      final x = photo('x', 4);
      expect(strategy.nextPhoto([a, c, x, d])!.file.path, '/fake/d.jpg');
      expect(strategy.nextPhoto([a, c, x, d])!.file.path, '/fake/x.jpg');
      expect(strategy.nextPhoto([a, c, x, d])!.file.path, '/fake/a.jpg');
    });
  });
}
