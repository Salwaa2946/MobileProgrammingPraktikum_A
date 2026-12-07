import 'package:alquran_app/pages/target_page.dart';
import 'package:alquran_app/services/target_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('fungsi tanggal dan format', () {
    test('awal minggu adalah hari Senin', () {
      // 5 Desember 2026 adalah hari Sabtu.
      expect(awalMinggu(DateTime(2026, 12, 5)), DateTime(2026, 11, 30));
      expect(awalMinggu(DateTime(2026, 11, 30)), DateTime(2026, 11, 30));
      expect(kunciMinggu(DateTime(2026, 12, 6)), '2026-11-30');
    });

    test('sisa hari dalam minggu', () {
      expect(sisaHariMinggu(DateTime(2026, 11, 30)), 7); // Senin
      expect(sisaHariMinggu(DateTime(2026, 12, 6)), 1); // Minggu
    });

    test('formatJuz memakai koma dan membuang nol', () {
      expect(formatJuz(3.0), '3');
      expect(formatJuz(3.24), '3,2');
    });
  });

  group('TargetMingguan', () {
    test('menghitung juz, progres, dan pesan', () {
      const t = TargetMingguan(targetJuz: 7, ayatMingguIni: 624); // sekitar 3 juz
      expect(t.tercapai, isFalse);
      expect(t.progres, greaterThan(0.4));
      expect(t.progres, lessThan(0.5));

      final pesan = pesanTarget(t, DateTime(2026, 12, 5)); // Sabtu
      expect(pesan, contains('Baru 3 dari 7 juz'));
      expect(pesan, contains('2 hari'));
    });

    test('target tercapai', () {
      const t = TargetMingguan(targetJuz: 7, ayatMingguIni: 1456);
      expect(t.tercapai, isTrue);
      expect(t.progres, 1.0);
      expect(pesanTarget(t, DateTime(2026, 12, 5)), contains('tercapai'));
    });
  });

  group('TargetService', () {
    test('menambah ayat dan reset saat minggu baru', () async {
      final service = TargetService();
      await service.tambahAyat(100, sekarang: DateTime(2026, 12, 5));
      await service.tambahAyat(50, sekarang: DateTime(2026, 12, 6));

      final minggu1 = await service.load(sekarang: DateTime(2026, 12, 6));
      expect(minggu1.ayatMingguIni, 150);

      final minggu2 = await service.load(sekarang: DateTime(2026, 12, 7));
      expect(minggu2.ayatMingguIni, 0);
    });

    test('target dibatasi 1 sampai 30 juz', () async {
      final service = TargetService();
      await service.setTarget(99);
      expect((await service.load()).targetJuz, 30);
      await service.setTarget(0);
      expect((await service.load()).targetJuz, 1);
    });
  });

  testWidgets('TargetPage dapat mengubah target', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TargetPage()));
    await tester.pumpAndSettle();
    expect(find.text('0 / 7 juz'), findsOneWidget);

    await tester.tap(find.byKey(const Key('target_tambah')));
    await tester.pumpAndSettle();
    expect(find.text('0 / 8 juz'), findsOneWidget);
  });
}