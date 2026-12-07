import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../data/juz.dart';
import '../data/urutan_wahyu.dart';
import '../models/surah.dart';
import '../services/history_service.dart';
import '../services/target_service.dart';
import '../services/quran_api_service.dart';
import '../widgets/state_views.dart';
import 'history_page.dart';
import 'profile_page.dart';
import 'doa_page.dart';
import 'surah_detail_page.dart';
import 'target_page.dart';


enum UrutanSurah { mushaf, wahyu, juz }

class SurahListPage extends StatefulWidget {
  final QuranApiService? service;

  const SurahListPage({super.key, this.service});

  @override
  State<SurahListPage> createState() => _SurahListPageState();
}

class _SurahListPageState extends State<SurahListPage> {
  late final QuranApiService _service;
  late Future<List<Surah>> _futureSurah;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  final HistoryService _history = HistoryService();
  HistoryEntry? _last;
  TargetMingguan? _target;
  UrutanSurah _urutan = UrutanSurah.mushaf;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? QuranApiService();
    _futureSurah = _service.fetchSurahList();
    _loadLast();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _futureSurah = _service.fetchSurahList();
    });
  }
  Future<void> _loadTarget() async {
    try {
      final t = await TargetService().load();
      if (!mounted) return;
      setState(() => _target = t);
      NotificationService.instance.jadwalkanUlang();
    } catch (_) {
    }
  }


  Future<void> _loadLast() async {
    _loadTarget();
    try {
      final list = await _history.load();
      if (!mounted) return;
      setState(() => _last = list.isEmpty ? null : list.first);
    } catch (_) {
    }
  }


  void _openDetail(
      int nomor,
      String namaLatin, {
        bool lanjutkan = false,
        int? mulaiAyat,
      }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SurahDetailPage(
          nomor: nomor,
          namaLatin: namaLatin,
          service: _service,
          lanjutkan: lanjutkan,
          mulaiAyat: mulaiAyat,
        ),
      ),
    ).then((_) => _loadLast());
  }

  List<Surah> _filter(List<Surah> all) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all
        .where(
          (s) =>
      s.namaLatin.toLowerCase().contains(q) ||
          s.arti.toLowerCase().contains(q) ||
          s.nomor.toString() == q,
    )
        .toList();
  }


  List<Surah> _sorted(List<Surah> list) {
    final hasil = List<Surah>.of(list);
    if (_urutan == UrutanSurah.wahyu) {
      hasil.sort(
            (a, b) =>
            urutanWahyuDari(a.nomor).compareTo(urutanWahyuDari(b.nomor)),
      );
    }
    return hasil;
  }


  List<_BarisJuz> _barisJuz(List<Surah> semua) {
    final perNomor = {for (final s in semua) s.nomor: s};
    final q = _query.trim().toLowerCase();
    final cocokJuz = RegExp(r'^juz\s*(\d+)$').firstMatch(q);
    final juzDicari = cocokJuz == null ? null : int.parse(cocokJuz.group(1)!);

    final hasil = <_BarisJuz>[];
    for (var juz = 1; juz <= awalJuz.length; juz++) {
      if (juzDicari != null && juzDicari != juz) continue;

      final bagian = bagianDalamJuz(
        juz,
            (nomor) => perNomor[nomor]?.jumlahAyat ?? 0,
      ).where((b) {
        final surah = perNomor[b.surah];
        if (surah == null) return false;
        if (juzDicari != null || q.isEmpty) return true;
        return surah.namaLatin.toLowerCase().contains(q) ||
            surah.arti.toLowerCase().contains(q) ||
            surah.nomor.toString() == q;
      }).toList();

      if (bagian.isEmpty) continue;
      hasil.add(_BarisJuz.judulJuz(juz));
      for (final b in bagian) {
        hasil.add(_BarisJuz.bagianSurah(b, perNomor[b.surah]!));
      }
    }
    return hasil;
  }

  Widget _daftarSurah(List<Surah> filtered) {
    if (filtered.isEmpty) {
      return const Center(child: Text('Surah tidak ditemukan'));
    }
    return ListView.builder(
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final surah = filtered[index];
        return _SurahTile(
          surah: surah,
          urutanTurun: _urutan == UrutanSurah.wahyu
              ? urutanWahyuDari(surah.nomor)
              : null,
          onTap: () => _openDetail(surah.nomor, surah.namaLatin),
        );
      },
    );
  }

  Widget _daftarJuz(List<Surah> semua) {
    final baris = _barisJuz(semua);
    if (baris.isEmpty) {
      return const Center(child: Text('Juz atau surah tidak ditemukan'));
    }
    return ListView.builder(
      itemCount: baris.length,
      itemBuilder: (context, index) {
        final item = baris[index];
        if (item.juz != null) return _JuzHeader(juz: item.juz!);
        final surah = item.surah!;
        return _JuzTile(
          surah: surah,
          bagian: item.bagian!,
          onTap: () => _openDetail(
            surah.nomor,
            surah.namaLatin,
            mulaiAyat: item.bagian!.dariAyat,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Surah Al-Qur'an"),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Riwayat',
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HistoryPage(service: _service),
                ),
              ).then((_) => _loadLast());
            },
      ),
            IconButton(
              tooltip: 'Profil',
              icon: const Icon(Icons.account_circle),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfilePage()),
                );
              },
            ),
          IconButton(
            tooltip: 'Doa',
            icon: const Icon(Icons.volunteer_activism),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DoaPage()),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Surah>>(
        future: _futureSurah,
        builder: (context, snapshot) {
          // Kondisi 1: Loading
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingView(message: 'Memuat daftar surah...');
          }

          // Kondisi 2: Error
          if (snapshot.hasError) {
            return ErrorView(
              message: describeError(snapshot.error),
              onRetry: _reload,
            );
          }

          // Kondisi 3: Success
          final semua = snapshot.data ?? <Surah>[];
          final filtered = _sorted(_filter(semua));
          return Column(
            children: [
              if (_last != null)
                _ContinueCard(
                  entry: _last!,
                  onTap: () => _openDetail(
                    _last!.nomor,
                    _last!.namaLatin,
                    lanjutkan: !_last!.selesai,
                  ),
                ),
              if (_target != null)
                TargetCard(
                  target: _target!,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TargetPage()),
                  ).then((_) => _loadTarget()),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Cari surah (nama, arti, nomor) atau "juz 30"',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                child: SegmentedButton<UrutanSurah>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: UrutanSurah.mushaf,
                      label: Text('Mushaf'),
                      icon: Icon(Icons.format_list_numbered),
                    ),
                    ButtonSegment(
                      value: UrutanSurah.wahyu,
                      label: Text('Turun'),
                      icon: Icon(Icons.history_edu),
                    ),
                    ButtonSegment(
                      value: UrutanSurah.juz,
                      label: Text('Juz'),
                      icon: Icon(Icons.layers),
                    ),
                  ],
                  selected: {_urutan},
                  onSelectionChanged: (pilihan) =>
                      setState(() => _urutan = pilihan.first),
                ),
              ),
              Expanded(
                child: _urutan == UrutanSurah.juz
                    ? _daftarJuz(semua)
                    : _daftarSurah(filtered),
              ),
            ],
          );
        },
      ),
    );
  }
}


class _BarisJuz {
  final int? juz;
  final JuzBagian? bagian;
  final Surah? surah;

  const _BarisJuz.judulJuz(this.juz)
      : bagian = null,
        surah = null;

  const _BarisJuz.bagianSurah(JuzBagian this.bagian, Surah this.surah)
      : juz = null;
}

class _SurahTile extends StatelessWidget {
  final Surah surah;
  final VoidCallback onTap;


  final int? urutanTurun;

  const _SurahTile({
    required this.surah,
    required this.onTap,
    this.urutanTurun,
  });

  @override
  Widget build(BuildContext context) {
    final info =
        '${surah.arti} • ${surah.jumlahAyat} ayat • ${surah.tempatTurun}';
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(child: Text('${urutanTurun ?? surah.nomor}')),
        title: Text(
          surah.namaLatin,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          urutanTurun == null ? info : 'Surah ke-${surah.nomor} • $info',
        ),
        trailing: Text(
          surah.nama,
          textDirection: TextDirection.rtl,
          style: const TextStyle(fontSize: 22),
        ),
        onTap: onTap,
      ),
    );
  }
}


class _JuzHeader extends StatelessWidget {
  final int juz;

  const _JuzHeader({required this.juz});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'Juz $juz',
        style: TextStyle(
          color: scheme.onPrimary,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }
}


class _JuzTile extends StatelessWidget {
  final Surah surah;
  final JuzBagian bagian;
  final VoidCallback onTap;

  const _JuzTile({
    required this.surah,
    required this.bagian,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final utuh = bagian.dariAyat == 1 && bagian.sampaiAyat == surah.jumlahAyat;
    final keterangan = utuh
        ? 'Seluruh surah • ${bagian.jumlah} ayat'
        : 'Ayat ${bagian.dariAyat}-${bagian.sampaiAyat} • ${bagian.jumlah} ayat';
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(child: Text('${surah.nomor}')),
        title: Text(
          surah.namaLatin,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(keterangan),
        trailing: Text(
          surah.nama,
          textDirection: TextDirection.rtl,
          style: const TextStyle(fontSize: 22),
        ),
        onTap: onTap,
      ),
    );
  }
}


class _ContinueCard extends StatelessWidget {
  final HistoryEntry entry;
  final VoidCallback onTap;

  const _ContinueCard({required this.entry, required this.onTap});

  String get _status {
    if (entry.selesai) return 'Selesai dibaca • ketuk untuk membaca lagi';
    if (entry.ayatTerakhir <= 0) return 'Belum selesai';
    return 'Sampai ayat ${entry.ayatTerakhir} dari ${entry.jumlahAyat}';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.primaryContainer,
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: ListTile(
        leading: const Icon(Icons.menu_book),
        title: const Text('Lanjutkan membaca'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${entry.namaLatin} (surah ke-${entry.nomor})'),
            Text(_status),
            if (entry.jumlahAyat > 0)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: LinearProgressIndicator(value: entry.progres),
              ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}