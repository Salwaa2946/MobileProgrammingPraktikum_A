import 'package:alquran_app/services/notification_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('pengaturan awal: mati, pukul 19:00', () async {
    final p = await NotificationService.instance.muatPengaturan();
    expect(p.aktif, isFalse);
    expect(p.waktu, '19:00');
  });

  test('pengaturan tersimpan dan terbaca kembali', () async {
    final service = NotificationService.instance;
    await service.simpanPengaturan(
      const PengaturanPengingat(aktif: true, jam: 5, menit: 30),
    );
    final p = await service.muatPengaturan();
    expect(p.aktif, isTrue);
    expect(p.waktu, '05:30');
  });

  test('jadwalkanUlang aman dipanggil saat pengingat mati', () async {
    await NotificationService.instance.jadwalkanUlang();
  });
}