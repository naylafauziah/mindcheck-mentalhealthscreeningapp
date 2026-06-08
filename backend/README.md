# Early Mental Health Detection System - Backend

Backend Flask untuk aplikasi deteksi dini kesehatan mental. API ini menangani autentikasi, profil pengguna, kuesioner SRQ-20, prediksi diagnosis menggunakan model ANN, riwayat diagnosis, edukasi, dan rekomendasi intervensi.

## Fitur Utama

- Registrasi, login, refresh token, dan verifikasi token menggunakan JWT.
- Update profil pengguna.
- Endpoint kuesioner 20 pertanyaan.
- Prediksi diagnosis berbasis model ANN.
- Penyimpanan riwayat diagnosis pengguna.
- Konten edukasi dan rekomendasi intervensi berdasarkan gejala.
- Dukungan database melalui SQLAlchemy.

## Tech Stack

- Python 3.8+
- Flask
- Flask-JWT-Extended
- Flask-Bcrypt
- Flask-SQLAlchemy
- Flask-CORS
- Marshmallow
- TensorFlow/Keras
- SQLite untuk default local development
- MySQL jika `DATABASE_URL` diarahkan ke database MySQL

## Struktur Folder

```text
backend/
|-- app/
|   |-- models/        # Model database SQLAlchemy
|   |-- routes/        # Blueprint endpoint API
|   |-- services/      # Logic autentikasi dan diagnosis
|   |-- utils/         # Schema, error handler, rule SRQ-20
|   |-- config.py      # Konfigurasi environment
|   `-- __init__.py    # App factory
|-- data/              # Data pendukung
|-- instance/          # File runtime lokal
|-- ml_model/          # File model machine learning
|-- reports/           # Report evaluasi/analisis
|-- src/               # Source tambahan eksperimen/model
|-- run.py             # Entry point server
|-- requirements.txt
|-- schema.sql
`-- README.md
```

## Prasyarat

- Python 3.8 atau lebih baru.
- Database lokal jika ingin menggunakan MySQL.
- File model tersedia di `ml_model/model.h5`.

## Instalasi

Masuk ke folder backend:

```bash
cd backend
```

Buat virtual environment:

```bash
python -m venv venv
```

Aktifkan virtual environment.

Windows:

```bash
venv\Scripts\activate
```

macOS/Linux:

```bash
source venv/bin/activate
```

Install dependency:

```bash
pip install -r requirements.txt
```

## Konfigurasi Environment

Buat file `.env` di folder `backend` jika belum ada.

Contoh konfigurasi:

```env
SECRET_KEY=your-secret-key
JWT_SECRET_KEY=your-jwt-secret-key
DATABASE_URL=sqlite:///database.db
```

Jika `DATABASE_URL` tidak diisi, aplikasi akan otomatis memakai SQLite lokal di `backend/database.db`.

Untuk MySQL, gunakan format seperti ini:

```env
DATABASE_URL=mysql+pymysql://root:password@localhost/mental_health_db
```

Jika memakai MySQL:

1. Buat database, misalnya `mental_health_db`.
2. Import `schema.sql` ke database tersebut.
3. Sesuaikan `DATABASE_URL` di `.env`.

## Model Machine Learning

Pastikan model tersedia di:

```text
ml_model/model.h5
```

Jika hanya ingin menjalankan server untuk testing awal dan file model belum tersedia, buat dummy model:

```bash
python generate_dummy_model.py
```

## Menjalankan Server

```bash
python run.py
```

Server berjalan di:

```text
http://localhost:5000
```

Health check:

```text
GET /health
```

## Endpoint API

### Authentication

```text
POST /api/auth/register
POST /api/auth/login
POST /api/auth/refresh
GET  /api/auth/verify
```

Contoh register:

```json
{
  "name": "John Doe",
  "email": "john@example.com",
  "password": "password123"
}
```

Contoh login:

```json
{
  "email": "john@example.com",
  "password": "password123"
}
```

### User

```text
PATCH /api/users/profile
```

Endpoint ini membutuhkan header:

```text
Authorization: Bearer <access_token>
```

### Mental Health

```text
GET  /api/questions
POST /api/diagnosis
GET  /api/history
GET  /api/education
GET  /api/intervention/<symptom>
```

Contoh body diagnosis:

```json
{
  "answers": [1, 0, 1, 1, 0, 0, 1, 1, 0, 1, 1, 0, 0, 1, 1, 0, 1, 1, 0, 1]
}
```

Endpoint yang membutuhkan login:

- `POST /api/diagnosis`
- `GET /api/history`
- `PATCH /api/users/profile`
- `GET /api/auth/verify`

## Smoke Test

Beberapa script pengujian tersedia di folder backend:

```bash
python smoke_test.py
python api_smoke_test.py
```

Pastikan server dan database sudah siap sebelum menjalankan smoke test.

## Catatan Keamanan

Jangan commit secret asli, token, password database, atau file `.env` produksi ke repository publik. Gunakan nilai dummy untuk dokumentasi dan simpan konfigurasi sensitif secara lokal.
