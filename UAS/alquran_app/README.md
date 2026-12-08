# Al-Qur'an Digital (Flutter)

Aplikasi mobile berbasis Flutter untuk mencari dan membaca surah Al-Qur'an. Data surah, ayat, dan tafsir diambil secara dinamis dari API publik [EQuran.id](https://equran.id). Project ini dibuat untuk tugas matakuliah **Pemrograman Mobile** dan dikembangkan dalam dua tahap:

| Folder | Tahap | Isi |
|---|---|---|
| [`UTS/alquran_app`](UTS/alquran_app) | UTS | Daftar surah, pencarian, dan detail ayat (2 halaman). |
| [`UAS/alquran_app`](UAS/alquran_app) | UAS | Pengembangan dari UTS: riwayat baca, urutan juz dan wahyu, tafsir, profil, doa, target mingguan, dan notifikasi (7 halaman). |

README ini menjelaskan versi **UAS**.

## Identitas

- **Nama:** Kurnia Salwa Zakia
- **NIM:** 240605110033
- **Kelas:** A
- **Matakuliah:** Pemrograman Mobile
- **Kampus:** UIN Maulana Malik Ibrahim Malang

## Fitur

### Dari UTS (tetap ada)
- Daftar 114 surah (nomor, nama Latin dan Arab, arti, jumlah ayat, tempat turun).
- Pencarian surah berdasarkan nama, arti, atau nomor.
- Detail surah: teks Arab, Latin, terjemahan, dan deskripsi.
- Penanganan loading, success, dan error dengan tombol **Coba Lagi** (`FutureBuilder`).

### Baru di UAS
| Fitur | Keterangan |
|---|---|
| Tiga mode urutan | Mushaf, urutan turun (wahyu), dan juz. Mode juz dapat dicari, misalnya `juz 30`. |
| Riwayat baca terperinci | Mencatat ayat terakhir, persentase progres, dan status selesai atau belum. |
| Lanjutkan membaca | Kartu di halaman awal yang membuka surah tepat di ayat terakhir. |
| Tafsir | Halaman tafsir per ayat dari endpoint API baru. |
| Profil pengguna | Profil lokal (nama, email) dengan validasi form, plus statistik membaca. |
| Doa | Doa sebelum dan sesudah membaca Al-Qur'an (Arab, Latin, arti) dengan tombol salin. Kartu doa juga muncul di akhir surah. |
| Target mingguan | Target juz per minggu, kartu capaian di halaman awal, dan kalimat sisa target per hari. |
| Notifikasi pengingat | Pengingat harian pada jam pilihan, berisi capaian target (misalnya "Baru 3 dari 7 juz minggu ini"). Android saja. |

## Tangkapan Layar

> Ganti berkas di bawah dengan screenshot aplikasimu (simpan di folder `docs/screenshots/`).

| Daftar surah | Mode juz | Detail surah |
|---|---|---|
| ![Daftar surah](docs/screenshots/daftar.png) | ![Mode juz](docs/screenshots/juz.png) | ![Detail surah](docs/screenshots/detail.png) |

| Riwayat | Tafsir | Profil |
|---|---|---|
| ![Riwayat](docs/screenshots/riwayat.png) | ![Tafsir](docs/screenshots/tafsir.png) | ![Profil](docs/screenshots/profil.png) |

| Doa | Target mingguan | Notifikasi |
|---|---|---|
| ![Doa](docs/screenshots/doa.png) | ![Target](docs/screenshots/target.png) | ![Notifikasi](docs/screenshots/notifikasi.png) |

## Sumber Data

### API EQuran.id (dinamis)
| Endpoint | Data |
|---|---|
| `https://equran.id/api/v2/surat` | Daftar 114 surah |
| `https://equran.id/api/v2/surat/{nomor}` | Detail satu surah beserta ayat |
| `https://equran.id/api/v2/tafsir/{nomor}` | Tafsir setiap ayat dalam satu surah |

### Data lokal (tidak tersedia di API)
| Data | Berkas | Catatan |
|---|---|---|
| Urutan turun 114 surah | `lib/data/urutan_wahyu.dart` | Diuji berisi tepat 114 nomor unik. |
| Batas awal 30 juz | `lib/data/juz.dart` | Diuji menutupi 6.236 ayat tepat satu kali. |
| Doa sebelum dan sesudah membaca | `lib/data/doa_quran.dart` | API hanya menyediakan doa sehari-hari. Teks diverifikasi dengan sumber pada laporan. |
| Riwayat, profil, target, dan pengaturan pengingat | `shared_preferences` | Data milik pengguna, disimpan di perangkat. |

## Teknologi

- Flutter dan Dart (Material 3)
- [`http`](https://pub.dev/packages/http): permintaan ke API
- [`shared_preferences`](https://pub.dev/packages/shared_preferences): riwayat, profil, target
- [`scrollable_positioned_list`](https://pub.dev/packages/scrollable_positioned_list): membuka surah di ayat tertentu dan melacak ayat yang terlihat
- [`flutter_local_notifications`](https://pub.dev/packages/flutter_local_notifications) dan [`timezone`](https://pub.dev/packages/timezone): notifikasi pengingat

## Struktur Project

```
lib/
├── main.dart
├── data/          urutan_wahyu.dart, juz.dart, doa_quran.dart
├── models/        surah.dart, surah_detail.dart, tafsir.dart
├── services/      quran_api_service.dart, history_service.dart,
│                  profile_service.dart, target_service.dart,
│                  notification_service.dart
├── pages/         surah_list_page.dart, surah_detail_page.dart,
│                  history_page.dart, tafsir_page.dart,
│                  profile_page.dart, doa_page.dart, target_page.dart
├── widgets/       state_views.dart
└── utils/         text_utils.dart
test/              quran_app_test.dart, juz_test.dart, history_test.dart,
                   profile_test.dart, doa_test.dart, target_test.dart,
                   notification_test.dart
```

## Cara Menjalankan

### Prasyarat
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (dikembangkan dengan Flutter 3.47, Dart 3.13)
- Android Studio (atau VS Code) dengan emulator Android, atau HP Android
- Koneksi internet (data diambil dari API)

### Langkah
```bash
git clone https://github.com/<username>/MobileProgrammingPraktikum_A.git
cd MobileProgrammingPraktikum_A/UAS/alquran_app

flutter pub get
flutter run
```

Pilih perangkat (emulator atau HP). Aplikasi juga dapat dijalankan di Chrome dengan `flutter run -d chrome`, tetapi **notifikasi hanya berfungsi di Android**.

### Catatan Android
Notifikasi membutuhkan pengaturan berikut (sudah ada di repositori ini):
- `android/app/build.gradle.kts`: `isCoreLibraryDesugaringEnabled = true`, `multiDexEnabled = true`, dan dependensi `desugar_jdk_libs`.
- `android/app/src/main/AndroidManifest.xml`: izin `RECEIVE_BOOT_COMPLETED` dan dua receiver notifikasi terjadwal.

Saat pertama kali mengaktifkan pengingat, izinkan notifikasi ketika diminta (Android 13 ke atas).

## Pengujian

```bash
flutter analyze
flutter test
```

Pengujian otomatis berjalan tanpa internet (memakai `MockClient` dan nilai awal `SharedPreferences` tiruan), mencakup: model dan parsing JSON, layanan API (sukses, status error, bukan JSON, gagal jaringan), data urutan wahyu dan juz, riwayat baca, profil, doa, target mingguan, dan pengaturan pengingat.

## Cara Kerja Singkat

- **Progres baca:** dihitung dari ayat terjauh yang pernah tampil di layar. Nilainya hanya naik, dan surah dianggap selesai bila ayat terakhir tercapai.
- **Target mingguan:** minggu dihitung Senin sampai Minggu. Ayat diubah menjadi juz dengan perkiraan 1 juz ≈ 208 ayat (6.236 ÷ 30), lalu hitungan di-reset setiap minggu baru.
- **Notifikasi:** dijadwalkan harian dengan alarm tidak presisi. Teks pesan dibuat ulang setiap kali pengguna kembali ke halaman awal.

## Keterbatasan

- Progres dan target dihitung dari ayat yang **tampil di layar**, sehingga tidak menjamin ayat benar-benar dibaca. Melompat ke suatu ayat dari daftar juz ikut menambah hitungan.
- Angka juz pada target adalah **perkiraan** karena panjang juz berbeda-beda.
- Profil bersifat **lokal** (tersimpan di perangkat), bukan akun online, sehingga tidak berpindah antarperangkat.
- Notifikasi hanya untuk **Android**, zona waktunya dikunci ke Asia/Jakarta, dan waktunya dapat meleset beberapa menit.
- Surah dan tafsir membutuhkan internet. Halaman akan menampilkan pesan error dan tombol **Coba Lagi** bila tidak ada koneksi.

## Pengembangan Selanjutnya

- Notifikasi mengikuti zona waktu perangkat dan mendukung iOS.
- Akun online dengan login (misalnya Firebase Authentication) agar riwayat tersinkron antarperangkat.
- Cache agar surah dan tafsir yang pernah dibuka dapat dibaca tanpa internet.
- Pemutar audio, penanda (bookmark), mode gelap, dan pengaturan ukuran huruf Arab.

## Sumber

- Data Al-Qur'an: [EQuran.id](https://equran.id)
- Dokumentasi: [Flutter](https://docs.flutter.dev), [Dart](https://dart.dev)
- Teks doa: lihat Daftar Pustaka pada laporan UAS.

## Lisensi

Project ini dibuat untuk keperluan pembelajaran. Data Al-Qur'an dan tafsir bersumber dari EQuran.id dan mengikuti ketentuan penyedianya.
