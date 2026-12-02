// test/poi_duplicate_images_test.dart
// Memastikan tidak ada foto yang sama tampil dua kali di halaman/galeri POI.
//
// Beberapa foto di assets/images/pois/ adalah salinan visual (isi sama, nama
// file berbeda) — ditemukan lewat perceptual hash. File-file itu tetap
// disimpan karena dipakai sebagai referensi computer vision, tetapi paling
// banyak SATU anggota tiap grup boleh ditampilkan dalam satu POI.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Grup foto yang secara visual identik.
const _visualDuplicateGroups = <List<String>>[
  ['p01_03.jpg', 'p01_04.jpg'],
  ['p02_07.jpg', 'p02_12.jpg'],
  ['p02_08.jpg', 'p02_10.jpg'],
  ['p03_01.jpg', 'p03_03.jpg'],
  ['p04_02.jpg', 'p04_11.jpg'],
  ['p04_03.jpg', 'p04_13.jpg'],
  ['p04_04.jpg', 'p04_14.jpg'],
  ['p04_05.jpg', 'p04_12.jpg'],
  ['p05_02.jpg', 'p05_03.jpg'],
  ['p07_01.jpg', 'p07_08.jpg'],
  ['p08_01.jpg', 'p08_06.jpg'],
  ['p08_02.jpg', 'p08_07.jpg'],
  ['p08_03.jpg', 'p08_08.jpg'],
  ['p08_04.jpg', 'p08_10.jpg'],
  ['p08_05.jpg', 'p08_09.jpg'],
  ['p09_01.jpg', 'p09_03.jpg'],
  ['p10_01.jpg', 'p10_03.jpg'],
];

void main() {
  final data = jsonDecode(File('assets/data/pois.json').readAsStringSync())
      as Map<String, dynamic>;
  final pois = (data['pois'] as List).cast<Map<String, dynamic>>();

  List<String> imagesOf(Map<String, dynamic> m) =>
      ((m['images'] as List?) ?? const []).cast<String>();

  for (final poi in pois) {
    final id = poi['id'];
    final sections =
        ((poi['sections'] as List?) ?? const []).cast<Map<String, dynamic>>();

    test('$id: tiap section tidak menampilkan path foto yang sama 2x', () {
      for (final s in sections) {
        final imgs = imagesOf(s);
        expect(imgs.toSet().length, imgs.length,
            reason: '$id/${s['title']} punya path duplikat: $imgs');
      }
    });

    test('$id: foto yang sama tidak muncul di 2 section berbeda', () {
      final seen = <String, String>{};
      for (final s in sections) {
        for (final img in imagesOf(s)) {
          expect(seen.containsKey(img), isFalse,
              reason: '$img muncul di "${seen[img]}" dan "${s['title']}"');
          seen[img] = s['title'] as String;
        }
      }
    });

    test('$id: tidak ada salinan visual yang tampil bersamaan', () {
      final shown = {
        ...imagesOf(poi),
        for (final s in sections) ...imagesOf(s),
      }.map((p) => p.split('/').last).toSet();
      for (final group in _visualDuplicateGroups) {
        final hits = group.where(shown.contains).toList();
        expect(hits.length, lessThanOrEqualTo(1),
            reason: '$id menampilkan foto identik: $hits');
      }
    });
  }
}
