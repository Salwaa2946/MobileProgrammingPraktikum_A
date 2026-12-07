import 'package:alquran_app/data/doa_quran.dart';
import 'package:alquran_app/pages/doa_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('data doa lengkap dan tidak kosong', () {
    for (final d in [...doaSebelumMembaca, ...doaSetelahMembaca]) {
      expect(d.judul, isNotEmpty);
      expect(d.arab, isNotEmpty);
      expect(d.latin, isNotEmpty);
      expect(d.arti, isNotEmpty);
    }
    expect(doaSebelumMembaca, isNotEmpty);
    expect(doaSetelahMembaca, isNotEmpty);
  });

  testWidgets('DoaPage menampilkan doa sebelum dan sesudah', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: DoaPage()));
    expect(find.text('Sebelum membaca'), findsOneWidget);
    expect(find.text('Basmalah'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Penutup bacaan'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Penutup bacaan'), findsOneWidget);
  });
}