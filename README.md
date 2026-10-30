# Moodesk - Frontend Prototype

Moodesk adalah aplikasi mobile untuk membantu mahasiswa mengelola tugas, menentukan prioritas menggunakan Eisenhower Matrix, melakukan mood & energy check-in, dan melihat progres penyelesaian tugas.

## Status project

Versi ini khusus **frontend/prototype**. Belum ada koneksi REST API, Firebase, maupun database. Data tugas dan check-in menggunakan dummy data yang disimpan sementara di memori aplikasi. Perubahan data akan kembali ke data contoh ketika aplikasi ditutup dan dibuka ulang.

## Teknologi

- Flutter 3.27.4
- Dart 3.6.x
- Material 3
- Tidak menggunakan package eksternal

## Halaman dan interaksi

- Splash screen dan Mood & Energy Check-in
- Home: ringkasan check-in, rekomendasi tugas, progres harian, deadline terdekat
- Tugas: pencarian, filter, tambah, ubah, tandai selesai, dan hapus tugas
- Prioritas: pengelompokan Eisenhower Matrix (Do First, Schedule, Limit, Reduce)
- Progres: ringkasan penyelesaian dan grafik aktivitas contoh
- Profil & Pengaturan: profil demo, edit nama, pengaturan pengingat demo, dan check-in ulang

## Catatan pengujian

Jika perintah `flutter create --platforms=android --project-name moodesk .` membuat file `test/widget_test.dart` bawaan yang memanggil `MyApp`, gunakan file `test/widget_test.dart` dari project ini. Widget utama aplikasi Moodesk bernama `MoodeskApp`, bukan `MyApp`.

## Menjalankan di MacBook

Pastikan Flutter 3.27.4 sudah terpasang dan terdeteksi:

```bash
flutter --version
```

Dari folder project, buat konfigurasi Android (folder `android/` sengaja belum disertakan supaya dibuat oleh Flutter SDK di laptop masing-masing):

```bash
flutter create --platforms=android --project-name moodesk .
flutter pub get
flutter analyze
flutter test
flutter run
```

Jika ingin mencoba di HP Android, aktifkan Developer Options dan USB Debugging, lalu sambungkan HP ke MacBook.

## Struktur folder

```text
lib/
├── main.dart
├── app.dart
├── core/
│   └── moodesk_controller.dart
├── data/
│   └── mock_tasks.dart
├── models/
│   ├── task.dart
│   └── check_in.dart
├── services/
│   └── recommendation_service.dart
├── screens/
│   ├── splash_screen.dart
│   ├── check_in_screen.dart
│   ├── main_shell.dart
│   ├── home_screen.dart
│   ├── tasks_screen.dart
│   ├── task_form_screen.dart
│   ├── priority_screen.dart
│   ├── progress_screen.dart
│   └── profile_screen.dart
└── widgets/
    └── moodesk_widgets.dart
```

## Catatan untuk integrasi backend nanti

Untuk tahap frontend ini, pengelolaan data dipusatkan di `MoodeskController` dan logika rekomendasi di `RecommendationService`. Saat REST API sudah siap, bagian dummy data dan operasi di controller dapat diganti dengan pemanggilan service API tanpa perlu mengubah seluruh tampilan halaman.
