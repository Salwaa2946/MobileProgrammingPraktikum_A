import 'package:flutter/material.dart';

import '../models/tafsir.dart';
import '../services/quran_api_service.dart';
import '../utils/text_utils.dart';
import '../widgets/state_views.dart';


class TafsirPage extends StatefulWidget {
  final int nomor;
  final String namaLatin;
  final QuranApiService? service;

  const TafsirPage({
    super.key,
    required this.nomor,
    required this.namaLatin,
    this.service,
  });

  @override
  State<TafsirPage> createState() => _TafsirPageState();
}

class _TafsirPageState extends State<TafsirPage> {
  late final QuranApiService _service;
  late Future<Tafsir> _future;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? QuranApiService();
    _future = _service.fetchTafsir(widget.nomor);
  }

  void _reload() {
    setState(() {
      _future = _service.fetchTafsir(widget.nomor);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tafsir ${widget.namaLatin}'),
        centerTitle: true,
      ),
      body: FutureBuilder<Tafsir>(
        future: _future,
        builder: (context, snapshot) {
          // Kondisi 1: Loading
          if (snapshot.connectionState != ConnectionState.done) {
            return LoadingView(
              message: 'Memuat tafsir ${widget.namaLatin}...',
            );
          }

          // Kondisi 2: Error
          if (snapshot.hasError) {
            return ErrorView(
              message: describeError(snapshot.error),
              onRetry: _reload,
            );
          }

          // Kondisi 3: Success
          final tafsir = snapshot.data!;
          if (tafsir.tafsir.isEmpty) {
            return const Center(
              child: Text('Tafsir belum tersedia untuk surah ini'),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 16),
            itemCount: tafsir.tafsir.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) return _TafsirHeader(tafsir: tafsir);
              return _TafsirTile(item: tafsir.tafsir[index - 1]);
            },
          );
        },
      ),
    );
  }
}

class _TafsirHeader extends StatelessWidget {
  final Tafsir tafsir;

  const _TafsirHeader({required this.tafsir});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.primaryContainer,
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              tafsir.nama,
              textDirection: TextDirection.rtl,
              style: const TextStyle(fontSize: 30),
            ),
            const SizedBox(height: 6),
            Text(
              '${tafsir.namaLatin} • ${tafsir.arti}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text('${tafsir.tempatTurun} • ${tafsir.jumlahAyat} ayat'),
            const SizedBox(height: 8),
            const Text(
              'Ketuk sebuah ayat untuk membaca tafsirnya.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _TafsirTile extends StatelessWidget {
  final TafsirAyat item;

  const _TafsirTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        title: Text(
          'Ayat ${item.ayat}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          ringkas(item.teks),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            item.teks,
            style: const TextStyle(height: 1.5),
          ),
        ],
      ),
    );
  }
}