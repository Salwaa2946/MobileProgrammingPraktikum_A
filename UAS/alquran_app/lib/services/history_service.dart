import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class HistoryEntry {
  final int nomor;
  final String namaLatin;


  final DateTime waktu;


  final int ayatTerakhir;


  final int jumlahAyat;

  const HistoryEntry({
    required this.nomor,
    required this.namaLatin,
    required this.waktu,
    this.ayatTerakhir = 0,
    this.jumlahAyat = 0,
  });

  bool get selesai => jumlahAyat > 0 && ayatTerakhir >= jumlahAyat;


  double get progres {
    if (jumlahAyat <= 0) return 0.0;
    return (ayatTerakhir / jumlahAyat).clamp(0.0, 1.0).toDouble();
  }

  HistoryEntry copyWith({
    DateTime? waktu,
    int? ayatTerakhir,
    int? jumlahAyat,
  }) {
    return HistoryEntry(
      nomor: nomor,
      namaLatin: namaLatin,
      waktu: waktu ?? this.waktu,
      ayatTerakhir: ayatTerakhir ?? this.ayatTerakhir,
      jumlahAyat: jumlahAyat ?? this.jumlahAyat,
    );
  }

  Map<String, dynamic> toJson() => {
    'nomor': nomor,
    'namaLatin': namaLatin,
    'waktu': waktu.toIso8601String(),
    'ayatTerakhir': ayatTerakhir,
    'jumlahAyat': jumlahAyat,
  };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    return HistoryEntry(
      nomor: (json['nomor'] as num).toInt(),
      namaLatin: json['namaLatin'] as String? ?? '',
      waktu: DateTime.tryParse(json['waktu'] as String? ?? '') ??
          DateTime.now(),
      ayatTerakhir: (json['ayatTerakhir'] as num?)?.toInt() ?? 0,
      jumlahAyat: (json['jumlahAyat'] as num?)?.toInt() ?? 0,
    );
  }
}


class HistoryService {
  static const String _key = 'riwayat_baca';
  static const int _maxItems = 20;


  Future<List<HistoryEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? <String>[];
    final hasil = <HistoryEntry>[];
    for (final s in raw) {
      try {
        hasil.add(
          HistoryEntry.fromJson(jsonDecode(s) as Map<String, dynamic>),
        );
      } catch (_) {
      }
    }
    return hasil;
  }


  Future<HistoryEntry?> cari(int nomor) async {
    final list = await load();
    for (final e in list) {
      if (e.nomor == nomor) return e;
    }
    return null;
  }


  Future<void> catatBuka(int nomor, String namaLatin, int jumlahAyat) async {
    final list = await load();
    final lama = list.where((e) => e.nomor == nomor).toList();
    final entri = lama.isEmpty
        ? HistoryEntry(
      nomor: nomor,
      namaLatin: namaLatin,
      waktu: DateTime.now(),
      jumlahAyat: jumlahAyat,
    )
        : lama.first.copyWith(waktu: DateTime.now(), jumlahAyat: jumlahAyat);
    list.removeWhere((e) => e.nomor == nomor);
    list.insert(0, entri);
    await _simpan(list);
  }


  Future<void> simpanProgres(int nomor, int ayat) async {
    final list = await load();
    final i = list.indexWhere((e) => e.nomor == nomor);
    if (i < 0) return;
    if (ayat <= list[i].ayatTerakhir) return;
    list[i] = list[i].copyWith(ayatTerakhir: ayat);
    await _simpan(list);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  Future<void> _simpan(List<HistoryEntry> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      list.take(_maxItems).map((e) => jsonEncode(e.toJson())).toList(),
    );
  }
}