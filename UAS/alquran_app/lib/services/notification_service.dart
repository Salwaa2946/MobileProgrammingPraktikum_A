import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'target_service.dart';


class PengaturanPengingat {
  final bool aktif;
  final int jam;
  final int menit;

  const PengaturanPengingat({this.aktif = false, this.jam = 19, this.menit = 0});

  String get waktu =>
      '${jam.toString().padLeft(2, '0')}:${menit.toString().padLeft(2, '0')}';
}


class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const String _kAktif = 'pengingat_aktif';
  static const String _kJam = 'pengingat_jam';
  static const String _kMenit = 'pengingat_menit';
  static const int _idPengingat = 1;
  static const int _idContoh = 2;

  final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();
  bool _siap = false;


  bool get didukung => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<PengaturanPengingat> muatPengaturan() async {
    final prefs = await SharedPreferences.getInstance();
    return PengaturanPengingat(
      aktif: prefs.getBool(_kAktif) ?? false,
      jam: prefs.getInt(_kJam) ?? 19,
      menit: prefs.getInt(_kMenit) ?? 0,
    );
  }

  Future<void> simpanPengaturan(PengaturanPengingat p) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kAktif, p.aktif);
    await prefs.setInt(_kJam, p.jam);
    await prefs.setInt(_kMenit, p.menit);
  }

  Future<void> _init() async {
    if (_siap) return;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _siap = true;
  }

  NotificationDetails get _detail => const NotificationDetails(
    android: AndroidNotificationDetails(
      'pengingat_baca',
      'Pengingat membaca',
      channelDescription: "Pengingat harian target membaca Al-Qur'an",
      importance: Importance.high,
      priority: Priority.high,
    ),
  );


  Future<bool> mintaIzin() async {
    if (!didukung) return false;
    try {
      await _init();
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final izin = await android?.requestNotificationsPermission();
      return izin ?? false;
    } catch (_) {
      return false;
    }
  }

  tz.TZDateTime _waktuBerikut(int jam, int menit) {
    final sekarang = tz.TZDateTime.now(tz.local);
    var jadwal = tz.TZDateTime(
      tz.local,
      sekarang.year,
      sekarang.month,
      sekarang.day,
      jam,
      menit,
    );
    if (jadwal.isBefore(sekarang)) {
      jadwal = jadwal.add(const Duration(days: 1));
    }
    return jadwal;
  }


  Future<void> jadwalkanUlang() async {
    try {
      final p = await muatPengaturan();
      if (!p.aktif || !didukung) return;
      await _init();
      final target = await TargetService().load();
      await _plugin.zonedSchedule(
        id: _idPengingat,
        title: "Pengingat membaca Al-Qur'an",
        body: pesanTarget(target, DateTime.now()),
        scheduledDate: _waktuBerikut(p.jam, p.menit),
        notificationDetails: _detail,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {
    }
  }

  Future<void> batalkan() async {
    if (!didukung) return;
    try {
      await _init();
      await _plugin.cancel(id: _idPengingat);
    } catch (_) {}
  }


  Future<bool> coba() async {
    if (!didukung) return false;
    try {
      await _init();
      final target = await TargetService().load();
      await _plugin.show(
        id: _idContoh,
        title: "Pengingat membaca Al-Qur'an",
        body: pesanTarget(target, DateTime.now()),
        notificationDetails: _detail,
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}