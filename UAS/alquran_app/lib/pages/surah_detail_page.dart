import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import '../models/surah_detail.dart';
import '../services/history_service.dart';
import '../services/target_service.dart';
import '../services/quran_api_service.dart';
import '../widgets/state_views.dart';
import 'tafsir_page.dart';


class SurahDetailPage extends StatefulWidget {
  final int nomor;
  final String namaLatin;
  final QuranApiService? service;


  final bool lanjutkan;


  final int? mulaiAyat;

  const SurahDetailPage({
    super.key,
    required this.nomor,
    required this.namaLatin,
    this.service,
    this.lanjutkan = false,
    this.mulaiAyat,
  });

  @override
  State<SurahDetailPage> createState() => _SurahDetailPageState();
}

class _SurahDetailPageState extends State<SurahDetailPage> {
  late final QuranApiService _service;
  final HistoryService _history = HistoryService();
  final ItemPositionsListener _positions = ItemPositionsListener.create();

  late Future<SurahDetail> _futureDetail;
  SurahDetail? _detail;


  int _ayatAwal = 1;


  int _terjauh = 0;
  Timer? _debounce;


  int _terjauhSesi = 0;
  int _sesiDicatat = 0;
  final TargetService _target = TargetService();

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? QuranApiService();
    _futureDetail = _load();
    _positions.itemPositions.addListener(_onPositions);
  }

  @override
  void dispose() {
    _positions.itemPositions.removeListener(_onPositions);
    _debounce?.cancel();
    _simpanSekarang();
    super.dispose();
  }


  Future<SurahDetail> _load() async {
    final detail = await _service.fetchSurahDetail(widget.nomor);
    _detail = detail;
    _ayatAwal = widget.mulaiAyat ?? 1;
    try {
      final lama = await _history.cari(widget.nomor);
      _terjauh = lama?.ayatTerakhir ?? 0;
      if (widget.mulaiAyat == null &&
          widget.lanjutkan &&
          lama != null &&
          !lama.selesai &&
          lama.ayatTerakhir > 1) {
        _ayatAwal = lama.ayatTerakhir;
      }
      await _history.catatBuka(
        widget.nomor,
        widget.namaLatin,
        detail.jumlahAyat,
      );
    } catch (_) {
    }
    return detail;
    _sesiDicatat = _ayatAwal > 1 ? _ayatAwal - 1 : 0;
    _terjauhSesi = _sesiDicatat;
  }


  void _reload() {
    setState(() {
      _futureDetail = _load();
    });
  }


  void _onPositions() {
    final detail = _detail;
    if (detail == null || detail.ayat.isEmpty) return;

    var indeksTerjauh = 0;
    for (final p in _positions.itemPositions.value) {
      final terlihat = p.itemTrailingEdge > 0 && p.itemLeadingEdge < 0.85;
      if (terlihat) indeksTerjauh = math.max(indeksTerjauh, p.index);
    }
    if (indeksTerjauh < 1 || indeksTerjauh > detail.ayat.length) return;

    final ayat = detail.ayat[indeksTerjauh - 1].nomorAyat;
    var berubah = false;
    if (ayat > _terjauhSesi) {
      _terjauhSesi = ayat;
      berubah = true;
    }
    if (ayat > _terjauh) {
      _terjauh = ayat;
      berubah = true;
    }
    if (berubah) {
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 700), _simpanSekarang);
    }
  }

  void _simpanSekarang() {
    if (_terjauh > 0) {
      _history.simpanProgres(widget.nomor, _terjauh).catchError((_) {});
    }
    final tambah = _terjauhSesi - _sesiDicatat;
    if (tambah > 0) {
      _sesiDicatat = _terjauhSesi;
      _target.tambahAyat(tambah).catchError((_) {});
    }
  }


  int _indeksAwal(SurahDetail detail) {
    if (_ayatAwal <= 1) return 0;
    final i = detail.ayat.indexWhere((a) => a.nomorAyat >= _ayatAwal);
    return i < 0 ? 0 : i + 1;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.namaLatin),
        centerTitle: true,
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.auto_stories),
            label: const Text('Tafsir'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TafsirPage(
                    nomor: widget.nomor,
                    namaLatin: widget.namaLatin,
                    service: _service,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<SurahDetail>(
        future: _futureDetail,
        builder: (context, snapshot) {
          // Kondisi 1: Loading
          if (snapshot.connectionState != ConnectionState.done) {
            return LoadingView(
              message: 'Memuat ayat ${widget.namaLatin}...',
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
          final detail = snapshot.data!;
          return ScrollablePositionedList.builder(
            itemPositionsListener: _positions,
            initialScrollIndex: _indeksAwal(detail),
            padding: const EdgeInsets.only(bottom: 16),
            itemCount: detail.ayat.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) return _HeaderCard(detail: detail);
              return _AyatCard(ayat: detail.ayat[index - 1]);
            },
          );
        },
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final SurahDetail detail;

  const _HeaderCard({required this.detail});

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
              detail.nama,
              textDirection: TextDirection.rtl,
              style: const TextStyle(fontSize: 34),
            ),
            const SizedBox(height: 8),
            Text(
              detail.arti,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text('${detail.tempatTurun} • ${detail.jumlahAyat} ayat'),
            if (detail.deskripsi.isNotEmpty)
              ExpansionTile(
                title: const Text('Tentang surah'),
                tilePadding: EdgeInsets.zero,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(detail.deskripsi),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _AyatCard extends StatelessWidget {
  final Ayat ayat;

  const _AyatCard({required this.ayat});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 14,
              child: Text(
                '${ayat.nomorAyat}',
                style: const TextStyle(fontSize: 12),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: Text(
                ayat.teksArab,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: const TextStyle(fontSize: 26, height: 1.9),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              ayat.teksLatin,
              style: TextStyle(
                fontStyle: FontStyle.italic,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(ayat.teksIndonesia),
          ],
        ),
      ),
    );
  }
}