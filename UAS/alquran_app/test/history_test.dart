import 'package:alquran_app/services/history_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('HistoryEntry', () {
    test('selesai dan progres dihitung dari ayatTerakhir', () {
      final penuh = HistoryEntry(
        nomor: 1,
        namaLatin: 'Al-Fatihah',
        waktu: DateTime(2026),
        ayatTerakhir: 7,
        jumlahAyat: 7,
      );
      expect(penuh.selesai, isTrue);
      expect(penuh.progres, 1.0);

      final sebagian = penuh.copyWith(ayatTerakhir: 3);
      expect(sebagian.selesai, isFalse);
      expect(sebagian.progres, closeTo(3 / 7, 0.0001));
    });

    test('data lama tanpa ayatTerakhir dibaca dengan nilai 0', () {
      final lama = HistoryEntry.fromJson({
        'nomor': 2,
        'namaLatin': 'Al-Baqarah',
        'waktu': '2026-11-22T10:00:00.000',
      });
      expect(lama.ayatTerakhir, 0);
      expect(lama.jumlahAyat, 0);
      expect(lama.selesai, isFalse);
    });
  });

  group('HistoryService', () {
    test('catatBuka menaruh surah terbaru di paling atas', () async {
      final s = HistoryService();
      await s.catatBuka(1, 'Al-Fatihah', 7);
      await s.catatBuka(2, 'Al-Baqarah', 286);
      final list = await s.load();
      expect(list.map((e) => e.nomor).toList(), [2, 1]);
    });

    test('simpanProgres menyimpan ayat terjauh dan tidak pernah mundur',
            () async {
          final s = HistoryService();
          await s.catatBuka(2, 'Al-Baqarah', 286);
          await s.simpanProgres(2, 120);
          await s.simpanProgres(2, 50);
          final e = await s.cari(2);
          expect(e!.ayatTerakhir, 120);
          expect(e.selesai, isFalse);
        });

    test('surah selesai saat ayat terakhirnya tercapai', () async {
      final s = HistoryService();
      await s.catatBuka(1, 'Al-Fatihah', 7);
      await s.simpanProgres(1, 7);
      expect((await s.cari(1))!.selesai, isTrue);
    });

    test('membuka ulang surah mempertahankan progres', () async {
      final s = HistoryService();
      await s.catatBuka(2, 'Al-Baqarah', 286);
      await s.simpanProgres(2, 120);
      await s.catatBuka(3, 'Ali Imran', 200);
      await s.catatBuka(2, 'Al-Baqarah', 286);
      final list = await s.load();
      expect(list.first.nomor, 2);
      expect(list.first.ayatTerakhir, 120);
    });

    test('clear menghapus seluruh riwayat', () async {
      final s = HistoryService();
      await s.catatBuka(1, 'Al-Fatihah', 7);
      await s.clear();
      expect(await s.load(), isEmpty);
    });
  });
}