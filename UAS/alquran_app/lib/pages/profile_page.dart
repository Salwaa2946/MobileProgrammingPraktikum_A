import 'package:flutter/material.dart';
import '../services/history_service.dart';
import '../services/profile_service.dart';
import '../widgets/state_views.dart';

const List<String> _bulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

String _formatTanggal(DateTime t) => '${t.day} ${_bulan[t.month - 1]} ${t.year}';


class _ProfileData {
  final UserProfile? profil;
  final List<HistoryEntry> riwayat;

  const _ProfileData(this.profil, this.riwayat);
}


class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ProfileService _profilService = ProfileService();
  final HistoryService _history = HistoryService();
  late Future<_ProfileData> _future;
  bool _mengubah = false;

  @override
  void initState() {
    super.initState();
    _future = _muat();
  }

  Future<_ProfileData> _muat() async {
    final profil = await _profilService.load();
    var riwayat = <HistoryEntry>[];
    try {
      riwayat = await _history.load();
    } catch (_) {
    }
    return _ProfileData(profil, riwayat);
  }

  void _muatUlang() {
    setState(() {
      _future = _muat();
    });
  }

  Future<void> _simpan(UserProfile? lama, String nama, String email) async {
    await _profilService.save(
      UserProfile(
        nama: nama,
        email: email,
        bergabung: lama?.bergabung ?? DateTime.now(),
      ),
    );
    if (!mounted) return;
    setState(() {
      _mengubah = false;
      _future = _muat();
    });
  }

  Future<void> _konfirmasiHapus() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus profil?'),
        content: const Text(
          'Data profil akan dihapus dari perangkat ini. '
              'Riwayat baca tidak ikut terhapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _profilService.clear();
      if (!mounted) return;
      setState(() {
        _mengubah = false;
        _future = _muat();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Saya'), centerTitle: true),
      body: FutureBuilder<_ProfileData>(
        future: _future,
        builder: (context, snapshot) {
          // Kondisi 1: Loading
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingView(message: 'Memuat profil...');
          }

          // Kondisi 2: Error
          if (snapshot.hasError) {
            return ErrorView(
              message: 'Profil tidak dapat dimuat.',
              onRetry: _muatUlang,
            );
          }

          // Kondisi 3: Success
          final data = snapshot.data!;
          final profil = data.profil;
          if (profil == null || _mengubah) {
            return _ProfileForm(
              awal: profil,
              onSimpan: (nama, email) => _simpan(profil, nama, email),
              onBatal: profil == null
                  ? null
                  : () => setState(() => _mengubah = false),
            );
          }
          return _ProfileView(
            profil: profil,
            riwayat: data.riwayat,
            onUbah: () => setState(() => _mengubah = true),
            onHapus: _konfirmasiHapus,
          );
        },
      ),
    );
  }
}


class _ProfileView extends StatelessWidget {
  final UserProfile profil;
  final List<HistoryEntry> riwayat;
  final VoidCallback onUbah;
  final VoidCallback onHapus;

  const _ProfileView({
    required this.profil,
    required this.riwayat,
    required this.onUbah,
    required this.onHapus,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final selesai = riwayat.where((e) => e.selesai).length;
    final berjalan = riwayat.length - selesai;
    final totalAyat = riwayat.fold<int>(0, (jumlah, e) => jumlah + e.ayatTerakhir);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: CircleAvatar(
            radius: 44,
            backgroundColor: scheme.primary,
            child: Text(
              profil.inisial,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: scheme.onPrimary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            profil.nama,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
        if (profil.email.isNotEmpty)
          Center(child: Text(profil.email)),
        const SizedBox(height: 4),
        Center(
          child: Text('Bergabung sejak ${_formatTanggal(profil.bergabung)}'),
        ),
        const SizedBox(height: 20),
        const Text(
          'Aktivitas membaca',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _StatCard(angka: selesai, label: 'Surah selesai'),
            _StatCard(angka: berjalan, label: 'Sedang dibaca'),
            _StatCard(angka: totalAyat, label: 'Ayat dicapai'),
          ],
        ),
        if (riwayat.isNotEmpty) ...[
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.menu_book),
              title: const Text('Terakhir dibaca'),
              subtitle: Text(riwayat.first.namaLatin),
            ),
          ),
        ],
        const SizedBox(height: 20),
        FilledButton.tonalIcon(
          onPressed: onUbah,
          icon: const Icon(Icons.edit),
          label: const Text('Ubah profil'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onHapus,
          icon: Icon(Icons.delete_outline, color: scheme.error),
          label: Text('Hapus profil', style: TextStyle(color: scheme.error)),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final int angka;
  final String label;

  const _StatCard({required this.angka, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          child: Column(
            children: [
              Text(
                '$angka',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(label, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}


class _ProfileForm extends StatefulWidget {
  final UserProfile? awal;
  final Future<void> Function(String nama, String email) onSimpan;
  final VoidCallback? onBatal;

  const _ProfileForm({
    required this.awal,
    required this.onSimpan,
    required this.onBatal,
  });

  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<_ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _email;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    _nama = TextEditingController(text: widget.awal?.nama ?? '');
    _email = TextEditingController(text: widget.awal?.email ?? '');
  }

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _menyimpan = true);
    try {
      await widget.onSimpan(_nama.text.trim(), _email.text.trim());
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final baru = widget.awal == null;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Icon(Icons.account_circle, size: 80),
        const SizedBox(height: 8),
        Text(
          baru ? 'Buat profil' : 'Ubah profil',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          'Data profil hanya disimpan di perangkat ini.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                key: const Key('field_nama'),
                controller: _nama,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) => (value == null || value.trim().length < 2)
                    ? 'Nama minimal 2 huruf'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('field_email'),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email (opsional)',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final teks = value?.trim() ?? '';
                  if (teks.isEmpty) return null;
                  final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(teks);
                  return valid ? null : 'Format email tidak valid';
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _menyimpan ? null : _submit,
          child: const Text('Simpan'),
        ),
        if (widget.onBatal != null)
          TextButton(onPressed: widget.onBatal, child: const Text('Batal')),
      ],
    );
  }
}