import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/doa_quran.dart';


class DoaPage extends StatelessWidget {
  const DoaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Doa Membaca Al-Qur'an"),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const _Judul("Sebelum membaca Al-Qur'an"),
          for (final d in doaSebelumMembaca) DoaCard(doa: d),
          const _Judul("Setelah membaca Al-Qur'an"),
          for (final d in doaSetelahMembaca) DoaCard(doa: d),
        ],
      ),
    );
  }
}

class _Judul extends StatelessWidget {
  final String teks;

  const _Judul(this.teks);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
      child: Text(
        teks,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class DoaCard extends StatelessWidget {
  final DoaItem doa;

  const DoaCard({super.key, required this.doa});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              doa.judul,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SelectableText(
                doa.arab,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: const TextStyle(fontSize: 26, height: 1.9),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              doa.latin,
              style: TextStyle(
                fontStyle: FontStyle.italic,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(doa.arti),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                icon: const Icon(Icons.copy, size: 18),
                label: const Text('Salin'),
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(text: '${doa.arab}\n\n${doa.latin}\n\n${doa.arti}'),
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Doa disalin')),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}