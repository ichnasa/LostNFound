# Integrasi Branch `feat/home-match-claim`

## Cakupan

Branch ini mengerjakan daftar dan pencarian laporan, filter, detail, Auto-Match, pengajuan/verifikasi klaim, endpoint baca/ubah/hapus laporan, serta pemeriksaan kecocokan berkala.

## Integrasi API

Base URL mengikuti `mobile/lib/app/config/env.dart`. Endpoint yang digunakan:

- `GET /api/reports`
- `GET /api/reports/{id}`
- `PUT /api/reports/{id}`
- `DELETE /api/reports/{id}`
- `GET /api/reports/{id}/matches`
- `GET /api/matches/check`
- `GET /api/reports/{id}/claims`
- `POST /api/reports/{id}/claims`
- `PUT /api/claims/{id}`

Header endpoint terproteksi menggunakan `Authorization: Bearer <token>`.

## Kontrak integrasi dengan Anggota 1 (Auth)

Saat login atau restore session berhasil, Auth harus mengisi token ke `ApiService` melalui `api.setToken(token)` sebelum pengguna diarahkan ke halaman Home.

Ketika Home dibuka, branch ini menyalin token dari `ApiService.token` ke SharedPreferences dengan key:

```dart
BackgroundService.authTokenPreferenceKey // 'auth_token'
```

Worker Android membaca token tersebut untuk memanggil endpoint `matches/check`. Saat pengguna logout dari Home, branch ini membatalkan pekerjaan terjadwal dan menghapus token lokal.

Jika Auth memiliki alur logout atau pergantian akun di tempat lain, pastikan alur tersebut juga membersihkan token dan sesi yang relevan.

## Batas kewenangan

- Pengguna hanya dapat mengubah atau menghapus laporan miliknya sendiri.
- Admin dapat mengelola seluruh laporan.
- Klaim hanya dapat diajukan pada laporan barang temuan oleh pengguna selain pemilik laporan.
- Hanya pemilik laporan atau admin yang dapat melihat daftar klaim dan menyetujui/menolak klaim.
- Klaim yang disetujui mengubah status laporan menjadi `claimed`.
- Skor Auto-Match adalah skor heuristik untuk mengurutkan kandidat, bukan keputusan final kepemilikan barang.
- Data OCR sensitif tidak disertakan pada respons publik.

## Pengujian

- Gunakan `FakeReportService` untuk pengujian service/UI tanpa backend.
- Gunakan `HttpReportService` untuk integrasi REST API.
- Jalankan backend dan migrasi sebelum menguji endpoint.
- Pemeriksaan periodik memakai Android WorkManager. Waktu eksekusinya mengikuti kebijakan OS dan tidak dijamin berjalan tepat pada menit tertentu.
