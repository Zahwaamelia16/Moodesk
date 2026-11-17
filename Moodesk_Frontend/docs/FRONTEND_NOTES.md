# Catatan Prototype Frontend

## Batasan versi saat ini

- Tidak ada Firebase, REST API, server, atau database.
- Semua tugas awal berasal dari `lib/data/mock_tasks.dart`.
- Perubahan tugas dan check-in dikelola oleh `lib/core/moodesk_controller.dart` menggunakan `ChangeNotifier` dan hanya bertahan selama aplikasi berjalan.
- Statistik chart pada halaman Progres masih berupa data ilustrasi. Angka total tugas dan status selesai mengikuti data demo yang ada.
- Toggle pengingat di Profil hanya mengubah tampilan switch; belum menjadwalkan notifikasi Android.
- Nama dan email pada Profil adalah data contoh yang bisa diedit di halaman tersebut selama aplikasi berjalan.

## Aturan prioritas pada prototype

1. Tugas penting dan deadline dalam 72 jam atau sudah terlewat: Do First.
2. Tugas penting dengan deadline lebih dari 72 jam: Schedule.
3. Tugas kurang penting dengan deadline dalam 72 jam: Limit.
4. Tugas kurang penting dengan deadline lebih dari 72 jam: Reduce.

Aturan ini merupakan aturan demo frontend dan perlu disepakati kembali ketika kelompok mengimplementasikan sistem rekomendasi final.

## Titik pengembangan selanjutnya

- Sesuaikan detail tampilan dengan hasil evaluasi kelompok.
- Ganti dummy data dengan REST API setelah backend dan kontrak endpoint siap.
- Simpan pengaturan profil serta check-in sesuai kebutuhan akhir.
- Implementasikan notifikasi deadline hanya setelah izin notifikasi dan jadwalnya disepakati.
