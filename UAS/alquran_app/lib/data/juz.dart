
const List<List<int>> awalJuz = [
  [1, 1], [2, 142], [2, 253], [3, 93], [4, 24],
  [4, 148], [5, 82], [6, 111], [7, 88], [8, 41],
  [9, 93], [11, 6], [12, 53], [15, 1], [17, 1],
  [18, 75], [21, 1], [23, 1], [25, 21], [27, 56],
  [29, 46], [33, 31], [36, 28], [39, 32], [41, 47],
  [46, 1], [51, 31], [58, 1], [67, 1], [78, 1],
];


int juzDariAyat(int surah, int ayat) {
  var juz = 1;
  for (var i = 0; i < awalJuz.length; i++) {
    final s = awalJuz[i][0];
    final a = awalJuz[i][1];
    if (surah > s || (surah == s && ayat >= a)) {
      juz = i + 1;
    } else {
      break;
    }
  }
  return juz;
}


class JuzBagian {
  final int juz;
  final int surah;
  final int dariAyat;
  final int sampaiAyat;

  const JuzBagian({
    required this.juz,
    required this.surah,
    required this.dariAyat,
    required this.sampaiAyat,
  });

  int get jumlah => sampaiAyat - dariAyat + 1;
}


List<JuzBagian> bagianDalamJuz(int juz, int Function(int surah) jumlahAyatSurah) {
  final awal = awalJuz[juz - 1];
  final s0 = awal[0];
  final a0 = awal[1];


  final int s1;
  final int a1;
  if (juz < awalJuz.length) {
    s1 = awalJuz[juz][0];
    a1 = awalJuz[juz][1];
  } else {
    s1 = 114;
    a1 = jumlahAyatSurah(114) + 1;
  }

  final hasil = <JuzBagian>[];
  for (var s = s0; s <= s1; s++) {
    final dari = s == s0 ? a0 : 1;
    final sampai = s == s1 ? a1 - 1 : jumlahAyatSurah(s);
    if (sampai >= dari) {
      hasil.add(
        JuzBagian(juz: juz, surah: s, dariAyat: dari, sampaiAyat: sampai),
      );
    }
  }
  return hasil;
}