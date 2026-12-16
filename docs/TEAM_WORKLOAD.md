# Pembagian Tugas Tim (3 Orang — Fullstack & Paralel)

Setiap anggota mengerjakan **1 *vertical slice*** lengkap (**System Design + Backend CI4 + Frontend Flutter + Unit/Widget Test**) pada branch masing-masing agar tidak saling memblokir.

---

## Anggota 1 — Core, Autentikasi & Fondasi (`feat/auth-core`)
* **Backend (`backend/`):**
  * `app/Controllers/Api/AuthController.php`: implementasi `register()`, `login()`, `me()`.
  * Verifikasi filter CORS (`app/Config/Cors.php`, `app/Config/Filters.php`) dan `Dockerfile`.
* **Frontend (`mobile/`):**
  * `lib/app/services/api_exception.dart`: pemetaan lengkap `DioException` & HTTP status (`400`, `401`, `403`, `404`, `5xx`).
  * `lib/app/controllers/auth_controller.dart`: `restoreSession()`, `login()`, `register()`, `logout()` via `shared_preferences`.
  * `lib/app/views/login_view.dart` & `lib/app/views/register_view.dart`.
* **Cara kerja non-blocking:** Langsung uji endpoint `/auth/*` dengan `curl`/Postman dan tulis unit test `ApiException` + widget test `LoginView` di `mobile/test/`.

---

## Anggota 2 — Google ML Kit, Pengolahan Hasil & Create Laporan (`feat/mlkit-create`)
* **Backend (`backend/`):**
  * `app/Controllers/Api/ReportController.php` (blok **Create & Upload**): implementasi `create()` dan `handleImageUpload()` (`FCPATH . 'uploads/reports'`).
* **Frontend (`mobile/`):**
  * `lib/app/services/scanner_service.dart` (`MlKitScannerService` pakai `google_mlkit_document_scanner`).
  * `lib/app/services/ocr_service.dart` (`MlKitOcrService` pakai `google_mlkit_text_recognition`).
  * `lib/app/services/ocr_parser.dart`: **pengolahan hasil OCR** (Regex NIM, nama pemilik, kategori otomatis, saran judul, keywords, deteksi blok sensitif NIK/alamat).
  * `lib/app/views/widgets/scan_preview.dart`: `CustomPainter` bounding box & sensor privasi.
  * `lib/app/controllers/report_form_controller.dart` & `lib/app/views/report_form_view.dart`.
* **Cara kerja non-blocking:**
  * Backend dites dengan `Bearer dev-token-mahasiswa` dari `DevSeeder` (tidak perlu tunggu Anggota 1).
  * Frontend dites dengan `FakeScannerService` & `FakeOcrService` (tidak perlu tunggu kamera fisik atau backend selesai).

---

## Anggota 3 — Daftar, Pencarian, Detail, Auto-Match, Klaim & Notifikasi (`feat/home-match-claim`)
* **Backend (`backend/`):**
  * `app/Controllers/Api/ReportController.php` (blok **Read/Update/Delete/Match**): `index()`, `show()`, `update()`, `delete()`, `matches()`, `checkMatches()`, `findMatchesForReport()`.
  * `app/Controllers/Api/ClaimController.php`: `index()`, `create()`, `update()` (approve/reject klaim).
* **Frontend (`mobile/`):**
  * `lib/app/services/report_service.dart`: implementasi HTTP calls via `ApiService` (menggantikan `FakeReportService` saat integrasi).
  * `lib/app/views/home_view.dart` + `widgets/report_card.dart` + `widgets/error_view.dart`: `FutureBuilder` 4 state, search, filter, `RefreshIndicator`.
  * `lib/app/controllers/detail_controller.dart` & `lib/app/views/detail_view.dart`: tampilkan hasil OCR, kandidat *Auto-Match*, ajukan/verifikasi klaim, ubah status, hapus.
  * `lib/app/services/notification_service.dart` & `lib/app/services/background_service.dart`.
* **Cara kerja non-blocking:**
  * Backend dites menggunakan 3 data awal dari `DevSeeder` + `Bearer dev-token-mahasiswa`.
  * Frontend dibangun & dites memakai `FakeReportService` yang sudah disediakan di kerangka `main` sehingga UI `HomeView` & `DetailView` selesai tanpa menunggu backend!

---

## Aturan Anti-Konflik Git
1. **Jangan edit file milik slice anggota lain** di branch fitur Anda.
2. **Daftarkan Controller per halaman** lewat `BindingsBuilder` di rute masing-masing di `app_pages.dart` (sudah dipisah per blok komentar).
3. **Pisahkan blok route** di `backend/app/Config/Routes.php` dan `mobile/lib/app/routes/app_pages.dart`.
4. **Saling review PR** sebelum merge ke `main` agar semua anggota memahami kode *frontend*, *backend*, dan desain fitur satu sama lain.
