import 'package:alquran_app/pages/profile_page.dart';
import 'package:alquran_app/services/profile_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('UserProfile dan ProfileService', () {
    test('inisial diambil dari nama depan dan belakang', () {
      final p = UserProfile(
        nama: 'Salwa Nur Aisyah',
        email: '',
        bergabung: DateTime(2026),
      );
      expect(p.inisial, 'SA');
      expect(p.copyWith(nama: 'Budi').inisial, 'B');
    });

    test('save, load, dan clear bekerja', () async {
      final service = ProfileService();
      expect(await service.load(), isNull);

      await service.save(
        UserProfile(nama: 'Salwa', email: 'a@b.co', bergabung: DateTime(2026, 11, 30)),
      );
      final hasil = await service.load();
      expect(hasil!.nama, 'Salwa');
      expect(hasil.email, 'a@b.co');

      await service.clear();
      expect(await service.load(), isNull);
    });
  });

  group('ProfilePage', () {
    testWidgets('menampilkan formulir saat belum ada profil', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ProfilePage()));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.text('Buat profil'), findsOneWidget);
      expect(find.text('Simpan'), findsOneWidget);
    });

    testWidgets('nama kosong menampilkan pesan validasi', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ProfilePage()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Simpan'));
      await tester.pump();
      expect(find.text('Nama minimal 2 huruf'), findsOneWidget);
    });

    testWidgets('email tidak valid menampilkan pesan validasi', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ProfilePage()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('field_nama')), 'Salwa Nur');
      await tester.enterText(find.byKey(const Key('field_email')), 'bukan-email');
      await tester.tap(find.text('Simpan'));
      await tester.pump();
      expect(find.text('Format email tidak valid'), findsOneWidget);
    });

    testWidgets('menyimpan profil lalu menampilkannya', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ProfilePage()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('field_nama')), 'Salwa Nur');
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      expect(find.text('Salwa Nur'), findsOneWidget);
      expect(find.text('Ubah profil'), findsOneWidget);
      expect(find.text('Aktivitas membaca'), findsOneWidget);
    });
  });
}