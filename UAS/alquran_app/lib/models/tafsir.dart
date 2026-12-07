import '../utils/text_utils.dart';

/// Tafsir untuk satu ayat.
class TafsirAyat {
  final int ayat;
  final String teks;

  const TafsirAyat({required this.ayat, required this.teks});

  factory TafsirAyat.fromJson(Map<String, dynamic> json) {
    return TafsirAyat(
      ayat: (json['ayat'] as num).toInt(),
      teks: json['teks'] as String? ?? '',
    );
  }
}

/// Model respons endpoint tafsir (`GET /api/v2/tafsir/{nomor}`).
class Tafsir {
  final int nomor;
  final String nama;
  final String namaLatin;
  final int jumlahAyat;
  final String tempatTurun;
  final String arti;
  final String deskripsi;
  final List<TafsirAyat> tafsir;

  const Tafsir({
    required this.nomor,
    required this.nama,
    required this.namaLatin,
    required this.jumlahAyat,
    required this.tempatTurun,
    required this.arti,
    required this.deskripsi,
    required this.tafsir,
  });

  factory Tafsir.fromJson(Map<String, dynamic> json) {
    final rawTafsir = json['tafsir'] as List<dynamic>? ?? <dynamic>[];
    return Tafsir(
      nomor: (json['nomor'] as num).toInt(),
      nama: json['nama'] as String? ?? '',
      namaLatin: json['namaLatin'] as String? ?? '',
      jumlahAyat: (json['jumlahAyat'] as num?)?.toInt() ?? 0,
      tempatTurun: json['tempatTurun'] as String? ?? '',
      arti: json['arti'] as String? ?? '',
      deskripsi: stripHtml(json['deskripsi'] as String? ?? ''),
      tafsir: rawTafsir
          .map((e) => TafsirAyat.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}