# Mental Health App - Frontend

Frontend Flutter untuk aplikasi deteksi dini kesehatan mental. Aplikasi ini terhubung ke backend Flask untuk autentikasi, pengisian kuesioner SRQ-20, hasil diagnosis, riwayat pemeriksaan, edukasi, dan rekomendasi intervensi.

## Fitur Utama

- Onboarding dan splash screen.
- Registrasi, login, verifikasi token, refresh token, dan edit profil.
- Kuesioner kesehatan mental berbasis 20 pertanyaan.
- Hasil diagnosis dengan skor dan kategori gejala.
- Riwayat diagnosis pengguna.
- Edukasi kesehatan mental dan detail rekomendasi intervensi.
- Penyimpanan token lokal menggunakan `shared_preferences`.

## Tech Stack

- Flutter SDK 3.5.4 atau lebih baru.
- Dart.
- Provider untuk state management.
- HTTP package untuk komunikasi API.
- Shared Preferences untuk penyimpanan token.
- Intl untuk format tanggal lokal Indonesia.
- Google Fonts dan asset lokal untuk tampilan aplikasi.

## Struktur Folder

```text
frontend/
|-- assets/
|   |-- icons/
|   `-- images/
|-- lib/
|   |-- core/          # Tema, warna, konfigurasi API, helper tampilan
|   |-- models/        # Model data response API
|   |-- providers/     # State management aplikasi
|   |-- screens/       # Halaman utama aplikasi
|   |-- services/      # API client, auth API, mental health API, token storage
|   `-- widgets/       # Komponen UI reusable
|-- test/
|-- pubspec.yaml
`-- README.md
```

## Prasyarat

- Flutter sudah terinstall dan bisa dijalankan dari terminal.
- Android Studio, emulator Android, atau device fisik untuk menjalankan aplikasi.
- Backend sudah berjalan dan bisa diakses dari device/emulator.

Cek instalasi Flutter:

```bash
flutter doctor
```

## Instalasi

Masuk ke folder frontend:

```bash
cd frontend
```

Install dependency:

```bash
flutter pub get
```

## Konfigurasi Backend URL

Base URL API ada di:

```text
lib/core/app_config.dart
```

Default saat ini:

- Android: `https://musket-skater-hacker.ngrok-free.dev`
- Platform lain: `http://127.0.0.1:5000`

Kamu bisa override base URL tanpa mengubah source code:

```bash
flutter run --dart-define=BASE_URL=http://127.0.0.1:5000
```

Untuk Android emulator yang mengakses backend lokal di komputer:

```bash
flutter run --dart-define=BASE_URL=http://10.0.2.2:5000
```

Untuk device fisik, gunakan IP komputer di jaringan yang sama atau URL tunnel seperti ngrok.

## Menjalankan Aplikasi

```bash
flutter run
```

Jika ingin memilih device:

```bash
flutter devices
flutter run -d <device_id>
```

## Build APK

```bash
flutter build apk --release
```

Output APK biasanya tersedia di:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Testing

Jalankan test Flutter:

```bash
flutter test
```

## Endpoint yang Digunakan

Frontend menggunakan endpoint backend berikut:

- `POST /api/auth/register`
- `POST /api/auth/login`
- `POST /api/auth/refresh`
- `GET /api/auth/verify`
- `PATCH /api/users/profile`
- `GET /api/questions`
- `POST /api/diagnosis`
- `GET /api/history`
- `GET /api/education`
- `GET /api/intervention/<symptom>`

## Catatan

Pastikan backend berjalan sebelum login atau mengambil data kuesioner. Jika muncul error koneksi, cek kembali `BASE_URL`, koneksi device/emulator, dan status server backend.
