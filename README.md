# LostNFound — Aplikasi Lost & Found Kampus

> **Integrated Project — Pengembangan Aplikasi Android Berbasis Google ML Kit dan REST API**

Proyek ini disiapkan dengan arsitektur **Contract-First + Vertical Slice** agar 3 anggota tim dapat mengembangkan **System Design, Backend (CodeIgniter 4), dan Frontend (Flutter MVC GetX)** secara **paralel tanpa saling menunggu (*non-blocking*)**.

---

## Arsitektur Sistem
```text
Pengguna → Android App (Flutter + GetX) → Google ML Kit (Scanner & OCR)
         → Pengolahan Hasil (Ekstraksi NIM/Nama/Keywords)
         → REST API (Dio → CodeIgniter 4) → Database (MySQL / MariaDB)
```

---

## Struktur Repository
```text
LostNFound/
├── README.md
├── docs/
│   ├── DATABASE.md         # Kontrak tabel SQL (users, reports, claims)
│   ├── API_SPEC.md         # Kontrak endpoint & format JSON REST API
│   └── TEAM_WORKLOAD.md    # Pembagian tugas 3 orang & workflow paralel
├── backend/                # Skeleton CodeIgniter 4 (Migrations, DevSeeder, Stub API)
└── mobile/                 # Skeleton Flutter MVC GetX (Models, Interfaces, Fakes)
```

---

## Quick Start (Untuk Semua Anggota)

### 1. Clone & Pilih Branch Tugas
```bash
git clone https://github.com/ichnasa/LostNFound.git
cd LostNFound

# Pilih branch sesuai pembagian tugas:
git checkout feat/auth-core         # Anggota 1
git checkout feat/mlkit-create      # Anggota 2
git checkout feat/home-match-claim  # Anggota 3
```

### 2. Jalankan Backend (CodeIgniter 4 + MySQL)
```bash
# Buat database MySQL terlebih dahulu:
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS lost_and_found_kampus CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"

cd backend
composer install
cp env.example .env
# Sesuaikan username/password MySQL di .env bila perlu
php spark migrate
php spark db:seed DevSeeder
php spark serve --host 0.0.0.0 --port 8080
```
> `DevSeeder` otomatis membuat akun dummy dengan token tetap (`Bearer dev-token-mahasiswa`) dan data awal `reports` sehingga Anggota 2 & 3 bisa langsung mengetes API tanpa menunggu fitur Auth selesai.

### 3. Jalankan Mobile (Flutter)
```bash
cd mobile
flutter pub get
cp config/env.example.json config/env.json
flutter analyze
flutter test
flutter run --dart-define-from-file=config/env.json
```

---

## Panduan Pembagian Tugas & Anti-Blocking
Lihat detail lengkap pembagian tugas full-stack dan cara kerja paralel di [docs/TEAM_WORKLOAD.md](docs/TEAM_WORKLOAD.md).
