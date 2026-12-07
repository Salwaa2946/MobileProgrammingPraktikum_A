import 'package:alquran_app/data/juz.dart';
import 'package:flutter_test/flutter_test.dart';

/// Jumlah ayat 114 surah (data uji).
const List<int> _jumlahAyat = [
  7, 286, 200, 176, 120, 165, 206, 75, 129, 109,
  123, 111, 43, 52, 99, 128, 111, 110, 98, 135,
  112, 78, 118, 64, 77, 227, 93, 88, 69, 60,
  34, 30, 73, 54, 45, 83, 182, 88, 75, 85,
  54, 53, 89, 59, 37, 35, 38, 29, 18, 45,
  60, 49, 62, 55, 78, 96, 29, 22, 24, 13,
  14, 11, 11, 18, 12, 12, 30, 52, 52, 44,
  28, 28, 20, 56, 40, 31, 50, 40, 46, 42,
  29, 19, 36, 25, 22, 17, 19, 26, 30, 20,
  15, 21, 11, 8, 8, 19, 5, 8, 8, 11,
  11, 8, 3, 9, 5, 4, 7, 3, 6, 3,
  5, 4, 5, 6,
];

int _jumlah(int surah) => _jumlahAyat[surah - 1];

void main() {
  test('data uji berisi 30 juz dan 114 surah', () {
    expect(awalJuz.length, 30);
    expect(_jumlahAyat.length, 114);
  });

  test('juzDariAyat mengenali batas juz', () {
    expect(juzDariAyat(1, 1), 1);
    expect(juzDariAyat(2, 141), 1);
    expect(juzDariAyat(2, 142), 2);
    expect(juzDariAyat(2, 253), 3);
    expect(juzDariAyat(114, 6), 30);
  });

  test('juz 1 berisi Al-Fatihah dan awal Al-Baqarah', () {
    final bagian = bagianDalamJuz(1, _jumlah);
    expect(bagian.length, 2);
    expect(bagian[0].surah, 1);
    expect(bagian[0].sampaiAyat, 7);
    expect(bagian[1].surah, 2);
    expect(bagian[1].dariAyat, 1);
    expect(bagian[1].sampaiAyat, 141);
  });

  test('seluruh 6236 ayat tercakup tepat satu kali oleh 30 juz', () {
    final tercakup = List<int>.filled(115, 0);
    var total = 0;
    for (var juz = 1; juz <= 30; juz++) {
      for (final b in bagianDalamJuz(juz, _jumlah)) {
        tercakup[b.surah] += b.jumlah;
        total += b.jumlah;
      }
    }
    expect(total, 6236);
    for (var s = 1; s <= 114; s++) {
      expect(tercakup[s], _jumlah(s), reason: 'surah $s');
    }
  });
}