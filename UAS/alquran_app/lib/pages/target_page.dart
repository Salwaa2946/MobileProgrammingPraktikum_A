import 'package:flutter/material.dart';

import '../services/notification_service.dart';
import '../services/target_service.dart';
import '../widgets/state_views.dart';


class TargetCard extends StatelessWidget {
  final TargetMingguan target;
  final VoidCallback onTap;

  const TargetCard({super.key, required this.target, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: ListTile(
        onTap: onTap,
        leading: Icon(target.tercapai ? Icons.emoji_events : Icons.flag),
        title: Text(
          'Target minggu ini: ${formatJuz(target.juzDibaca)} / ${target.targetJuz} juz',
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: LinearProgressIndicator(value: target.progres),
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}


class TargetPage extends StatefulWidget {
  const TargetPage({super.key});

  @override
  State<TargetPage> createState() => _TargetPageState();
}

class _TargetPageState extends State<TargetPage> {
  final TargetService _service = TargetService();
  final NotificationService _notif = NotificationService.instance;
  late Future<TargetMingguan> _future;
  PengaturanPengingat _pengaturan = const PengaturanPengingat();

  @override
  void initState() {
    super.initState();
    _future = _service.load();
    _muatPengaturan();
  }

  Future<void> _muatPengaturan() async {
    final p = await _notif.muatPengaturan();
    if (!mounted) return;
    setState(() => _pengaturan = p);
  }

  void _muatUlang() {
    setState(() {
      _future = _service.load();
    });
  }

  Future<void> _ubahTarget(int baru) async {
    await _service.setTarget(baru);
    if (!mounted) return;
    _muatUlang();
    _notif.jadwalkanUlang();
  }

  void _info(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _ubahSaklar(bool nilai) async {
    if (nilai) {
      final izin = await _notif.mintaIzin();
      if (!mounted) return;
      if (!izin) {
        _info('Izin notifikasi ditolak. Aktifkan lewat pengaturan perangkat.');
        return;
      }
    }
    final baru = PengaturanPengingat(
      aktif: nilai,
      jam: _pengaturan.jam,
      menit: _pengaturan.menit,
    );
    await _notif.simpanPengaturan(baru);
    if (nilai) {
      await _notif.jadwalkanUlang();
    } else {
      await _notif.batalkan();
    }
    if (!mounted) return;
    setState(() => _pengaturan = baru);
    _info(nilai
        ? 'Pengingat aktif setiap pukul ${baru.waktu}'
        : 'Pengingat dimatikan');
  }

  Future<void> _pilihJam() async {
    final hasil = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _pengaturan.jam, minute: _pengaturan.menit),
    );
    if (hasil == null) return;
    final baru = PengaturanPengingat(
      aktif: _pengaturan.aktif,
      jam: hasil.hour,
      menit: hasil.minute,
    );
    await _notif.simpanPengaturan(baru);
    await _notif.jadwalkanUlang();
    if (!mounted) return;
    setState(() => _pengaturan = baru);
  }

  Future<void> _coba() async {
    final ok = await _notif.coba();
    if (!mounted) return;
    if (!ok) _info('Notifikasi tidak dapat ditampilkan. Cek izin notifikasi.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Target Mingguan'), centerTitle: true),
      body: FutureBuilder<TargetMingguan>(
        future: _future,
        builder: (context, snapshot) {
          // Kondisi 1: Loading
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingView(message: 'Memuat target...');
          }

          // Kondisi 2: Error
          if (snapshot.hasError) {
            return ErrorView(
              message: 'Target tidak dapat dimuat.',
              onRetry: _muatUlang,
            );
          }

          // Kondisi 3: Success
          final t = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Minggu ini'),
                      const SizedBox(height: 4),
                      Text(
                        '${formatJuz(t.juzDibaca)} / ${t.targetJuz} juz',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(value: t.progres, minHeight: 10),
                      const SizedBox(height: 12),
                      Text(pesanTarget(t, DateTime.now())),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Target per minggu',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    key: const Key('target_kurang'),
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: t.targetJuz > 1
                        ? () => _ubahTarget(t.targetJuz - 1)
                        : null,
                  ),
                  Text('${t.targetJuz} juz', style: const TextStyle(fontSize: 20)),
                  IconButton(
                    key: const Key('target_tambah'),
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: t.targetJuz < 30
                        ? () => _ubahTarget(t.targetJuz + 1)
                        : null,
                  ),
                ],
              ),
              const Divider(height: 32),
              const Text(
                'Pengingat membaca',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              if (!_notif.didukung)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Notifikasi hanya tersedia pada aplikasi Android '
                        '(tidak di browser).',
                  ),
                )
              else ...[
                SwitchListTile(
                  key: const Key('saklar_pengingat'),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Ingatkan saya setiap hari'),
                  subtitle: const Text(
                    'Pesan berisi capaian target minggu ini.',
                  ),
                  value: _pengaturan.aktif,
                  onChanged: _ubahSaklar,
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.schedule),
                  title: const Text('Jam pengingat'),
                  trailing: Text(
                    _pengaturan.waktu,
                    style: const TextStyle(fontSize: 18),
                  ),
                  onTap: _pilihJam,
                ),
                OutlinedButton.icon(
                  onPressed: _coba,
                  icon: const Icon(Icons.notifications_active),
                  label: const Text('Coba notifikasi sekarang'),
                ),
              ],
              const SizedBox(height: 16),
              const Text(
                'Catatan: 1 juz dihitung sekitar 208 ayat. Yang dihitung adalah '
                    'ayat yang tampil di layar saat membaca, sehingga angkanya '
                    'perkiraan dan tidak menjamin ayat benar-benar dibaca. Pesan '
                    'pengingat diperbarui setiap kali kamu kembali ke halaman awal.',
              ),
            ],
          );
        },
      ),
    );
  }
}