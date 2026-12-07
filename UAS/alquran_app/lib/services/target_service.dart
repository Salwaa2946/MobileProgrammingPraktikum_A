import 'package:shared_preferences/shared_preferences.dart';


const double ayatPerJuz = 6236 / 30;


DateTime awalMinggu(DateTime t) =>
    DateTime(t.year, t.month, t.day - (t.weekday - 1));

String kunciMinggu(DateTime t) {
  final a = awalMinggu(t);
  final bulan = a.month.toString().padLeft(2, '0');
  final hari = a.day.toString().padLeft(2, '0');
  return '${a.year}-$bulan-$hari';
}


int sisaHariMinggu(DateTime t) => 8 - t.weekday;

String formatJuz(double nilai) {
  final teks = nilai.toStringAsFixed(1);
  final bersih =
  teks.endsWith('.0') ? teks.substring(0, teks.length - 2) : teks;
  return bersih.replaceAll('.', ',');
}


class TargetMingguan {
  final int targetJuz;
  final int ayatMingguIni;

  const TargetMingguan({required this.targetJuz, required this.ayatMingguIni});

  double get juzDibaca => ayatMingguIni / ayatPerJuz;

  double get progres => targetJuz <= 0
      ? 0.0
      : (juzDibaca / targetJuz).clamp(0.0, 1.0).toDouble();

  bool get tercapai => juzDibaca >= targetJuz;

  double get sisaJuz => tercapai ? 0.0 : targetJuz - juzDibaca;
}


String pesanTarget(TargetMingguan t, DateTime sekarang) {
  if (t.tercapai) {
    return 'Target minggu ini tercapai: ${formatJuz(t.juzDibaca)} dari '
        '${t.targetJuz} juz. Alhamdulillah!';
  }
  final hari = sisaHariMinggu(sekarang);
  final perHari = t.sisaJuz / hari;
  return 'Baru ${formatJuz(t.juzDibaca)} dari ${t.targetJuz} juz minggu ini. '
      'Sisa ${formatJuz(t.sisaJuz)} juz dalam $hari hari '
      '(sekitar ${formatJuz(perHari)} juz per hari).';
}

class TargetService {
  static const String _kTarget = 'target_juz_mingguan';
  static const String _kMinggu = 'target_minggu';
  static const String _kAyat = 'target_ayat_minggu';
  static const int targetAwal = 7;

  Future<TargetMingguan> load({DateTime? sekarang}) async {
    final prefs = await SharedPreferences.getInstance();
    final kunci = kunciMinggu(sekarang ?? DateTime.now());
    final target = prefs.getInt(_kTarget) ?? targetAwal;
    final ayat =
    prefs.getString(_kMinggu) == kunci ? (prefs.getInt(_kAyat) ?? 0) : 0;
    return TargetMingguan(targetJuz: target, ayatMingguIni: ayat);
  }

  Future<void> setTarget(int juz) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kTarget, juz.clamp(1, 30).toInt());
  }

  Future<void> tambahAyat(int jumlah, {DateTime? sekarang}) async {
    if (jumlah <= 0) return;
    final prefs = await SharedPreferences.getInstance();
    final kunci = kunciMinggu(sekarang ?? DateTime.now());
    final lama =
    prefs.getString(_kMinggu) == kunci ? (prefs.getInt(_kAyat) ?? 0) : 0;
    await prefs.setString(_kMinggu, kunci);
    await prefs.setInt(_kAyat, lama + jumlah);
  }
}