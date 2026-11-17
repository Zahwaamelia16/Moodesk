# Moodesk

Moodesk adalah aplikasi produktivitas harian yang membantu mahasiswa mengatur tugas berdasarkan tingkat kepentingan, urgensi, dan kebutuhan energi. Aplikasi ini menggunakan metode **Eisenhower Matrix** untuk membantu pengguna menentukan prioritas tugas agar aktivitas sehari-hari menjadi lebih terorganisir.

## Fitur Utama

- **Manajemen Tugas** — Menambahkan, mengubah, menghapus, dan menyelesaikan tugas.
- **Eisenhower Matrix** — Mengelompokkan tugas berdasarkan tingkat kepentingan dan urgensi.
- **Mood Check-In** — Mencatat suasana hati pengguna setiap hari.
- **Energy Check-In** — Mencatat tingkat energi pengguna.
- **Rekomendasi Tugas** — Memberikan rekomendasi tugas berdasarkan prioritas dan kondisi energi.
- **Push Notification** — Mendukung notifikasi pengingat tugas melalui Firebase Cloud Messaging.

## Teknologi yang Digunakan

| Bagian | Teknologi |
|---|---|
| Frontend | Flutter |
| Backend | Node.js, Express.js |
| Database | PostgreSQL |
| Push Notification | Firebase Cloud Messaging |
| Authentication | JWT dan bcrypt |
| API Testing | Postman |

## Struktur Repository

```text
Moodesk/
├── Moodesk_Frontend/
│   ├── android/
│   ├── assets/
│   ├── lib/
│   └── pubspec.yaml
│
├── Moodesk_Backend/
│   ├── src/
│   │   ├── config/
│   │   ├── controllers/
│   │   ├── middleware/
│   │   ├── models/
│   │   ├── routes/
│   │   ├── services/
│   │   └── server.js
│   ├── moodesk.sql
│   ├── .env.example
│   └── package.json
│
└── README.md
```

## Persyaratan

Pastikan perangkat sudah memiliki:
- Flutter SDK
- Dart SDK
- Node.js dan npm
- PostgreSQL
- Android Studio atau Visual Studio Code
- Git

## Cara Menjalankan Backend

1. Masuk ke folder backend:

```bash
cd Moodesk_Backend
```

2. Install dependencies:

```bash
npm install
```

3. Buat database PostgreSQL dengan nama `moodesk_db`.

4. Import file `moodesk.sql` ke database PostgreSQL.

5. Salin file `.env.example` menjadi `.env`, kemudian sesuaikan konfigurasi database dan JWT:

```env
PORT=3000

DB_HOST=localhost
DB_PORT=5432
DB_NAME=moodesk_db
DB_USER=postgres
DB_PASSWORD=your_password

JWT_SECRET=your_jwt_secret
JWT_EXPIRES_IN=7d
```

6. Siapkan file kredensial Firebase Admin SDK bernama `firebase-service-account.json` di folder `Moodesk_Backend` untuk kebutuhan push notification.

7. Jalankan backend:

```bash
npm run dev
```

Backend berjalan pada:

```text
http://localhost:3000
```

## Cara Menjalankan Frontend

1. Buka terminal baru dan masuk ke folder frontend:

```bash
cd Moodesk_Frontend
```

2. Install dependencies Flutter:

```bash
flutter pub get
```

3. Pastikan konfigurasi Firebase Android sudah tersedia pada lokasi yang sesuai.

4. Jalankan aplikasi:

```bash
flutter run
```

## API Backend

Backend menyediakan beberapa endpoint REST API berikut:

| Modul | Endpoint |
|---|---|
| Authentication | `/api/auth` |
| Tasks | `/api/tasks` |
| Mood & Energy Check-In | `/api/check-ins` |
| User Settings | `/api/settings` |
| Device Registration | `/api/devices` |
| Notifications | `/api/notifications` |

Sebagian besar endpoint memerlukan autentikasi menggunakan JWT.

## Catatan Keamanan

- File `.env` tidak boleh diunggah ke repository.
- File `firebase-service-account.json` bersifat rahasia dan tidak boleh diunggah ke repository.
- Folder `node_modules/`, `.dart_tool/`, dan `build/` tidak perlu diunggah.
- Gunakan `.env.example` sebagai contoh konfigurasi backend.

## Tim Pengembang

**Kelompok 6 — Sistem Informasi 2024 A**

- Kirana
- Arofatul
- Agia
- Zahwa

---

*Project Moodesk — Pemrograman Aplikasi Bergerak (PAB).* 