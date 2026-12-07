import 'package:flutter/material.dart';

import '../services/history_service.dart';
import '../services/quran_api_service.dart';
import '../widgets/state_views.dart';
import 'surah_detail_page.dart';


class HistoryPage extends StatefulWidget {
  final QuranApiService service;

  const HistoryPage({super.key, required this.service});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final HistoryService _history = HistoryService();
  late Future<List<HistoryEntry>> _future;

  @override
  void initState() {
    super.initState();
    _future = _history.load();
  }

  void _reload() {
    setState(() {
      _future = _history.load();
    });
  }

  Future<void> _confirmClear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus riwayat?'),
        content: const Text('Semua riwayat dan progres baca akan dihapus.'),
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
      await _history.clear();
      if (!mounted) return;
      _reload();
    }
  }

  String _formatWaktu(DateTime t) {
    String dua(int n) => n.toString().padLeft(2, '0');
    return '${dua(t.day)}/${dua(t.month)}/${t.year} ${dua(t.hour)}:${dua(t.minute)}';
  }

  String _statusTeks(HistoryEntry e) {
    if (e.selesai) return 'Selesai dibaca • ${e.jumlahAyat} ayat';
    if (e.ayatTerakhir <= 0) {
      return 'Belum selesai • belum ada ayat yang dibaca';
    }
    return 'Belum selesai • sampai ayat ${e.ayatTerakhir} dari ${e.jumlahAyat}';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Baca'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Hapus riwayat',
            icon: const Icon(Icons.delete_outline),
            onPressed: _confirmClear,
          ),
        ],
      ),
      body: FutureBuilder<List<HistoryEntry>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingView(message: 'Memuat riwayat...');
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: 'Riwayat tidak dapat dimuat.',
              onRetry: _reload,
            );
          }
          final items = snapshot.data ?? <HistoryEntry>[];
          if (items.isEmpty) {
            return const Center(child: Text('Belum ada riwayat baca'));
          }
          final jumlahSelesai = items.where((e) => e.selesai).length;
          return ListView.builder(
            itemCount: items.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text(
                    '$jumlahSelesai selesai • '
                        '${items.length - jumlahSelesai} belum selesai',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                );
              }
              final item = items[index - 1];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(child: Text('${item.nomor}')),
                  title: Text(
                    item.namaLatin,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_statusTeks(item)),
                      if (item.jumlahAyat > 0)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: LinearProgressIndicator(value: item.progres),
                        ),
                      Text(
                        'Dibuka ${_formatWaktu(item.waktu)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  trailing: item.selesai
                      ? Icon(Icons.check_circle, color: scheme.primary)
                      : const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SurahDetailPage(
                          nomor: item.nomor,
                          namaLatin: item.namaLatin,
                          service: widget.service,
                          lanjutkan: !item.selesai,
                        ),
                      ),
                    ).then((_) => _reload());
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}